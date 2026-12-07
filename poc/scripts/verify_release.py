#!/usr/bin/env python3
"""Verify a trusted RevenueWatch ZIP in an isolated HOME, using the chosen Python."""
from __future__ import annotations
import argparse
import json
import os
from pathlib import Path
import socket
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import zipfile


def run(command,cwd,env):
    result=subprocess.run(command,cwd=cwd,env=env,text=True,capture_output=True,timeout=180)
    if result.returncode:
        raise RuntimeError('Command failed: '+' '.join(command)+'\n'+result.stdout[-5000:]+result.stderr[-5000:])
    return result.stdout+result.stderr


def http(base,path,data=None,origin=None):
    headers={'Accept':'application/json'}
    if data is not None:headers['Content-Type']='application/json'
    if origin:headers['Origin']=origin
    request=urllib.request.Request(base+path,data=json.dumps(data).encode() if data is not None else None,headers=headers)
    try:
        with urllib.request.urlopen(request,timeout=15) as response:return response.status,response.read()
    except urllib.error.HTTPError as error:
        try:return error.code,error.read()
        finally:error.close()


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive',type=Path)
    parser.add_argument('--python',default=sys.executable)
    args=parser.parse_args()
    report={'archive':args.archive.name,'isolated_home':True,'provider_credentials_available':False}
    with tempfile.TemporaryDirectory(prefix='revenuewatch-clean-release-') as temporary:
        folder=Path(temporary)
        with zipfile.ZipFile(args.archive) as archive:
            for name in archive.namelist():
                if Path(name).is_absolute() or '..' in Path(name).parts or not name.startswith('revenuewatch-poc/'):
                    raise RuntimeError('Unsafe archive member')
            archive.extractall(folder)
        source=folder/'revenuewatch-poc'
        env={k:v for k,v in os.environ.items() if not k.startswith(('MONETA_','REVENUECAT_')) and k!='PYTHONPATH'}
        home=folder/'home';home.mkdir()
        env.update(HOME=str(home),MONETA_DATA_DIR=str(folder/'private'),MONETA_ENV_FILE=str(folder/'absent.env'),MONETA_HOST='127.0.0.1',MONETA_LAN_NO_AUTH='1',MONETA_TRUSTED_NETWORKS='127.0.0.0/8',MONETA_LIVE_TESTS='0',PYTHONNOUSERSITE='1')
        tests=run([args.python,'-W','error::ResourceWarning','-m','unittest','discover','-s','tests','-v'],source,env)
        report['python_test_summary']=[line for line in tests.splitlines() if line.startswith(('Ran ','OK','FAILED'))]
        jsfiles=sorted((source/'static/js/tests').glob('*.test.mjs'))
        node=run(['node','--experimental-default-type=module','--test',*[str(p) for p in jsfiles]],source,env)
        report['frontend_test_summary']=[line for line in node.splitlines() if line.startswith(('# tests ','# pass ','# fail ','# skipped '))]
        run([args.python,'sync_transactions.py','--help'],source,env)
        with socket.socket() as sock:
            sock.bind(('127.0.0.1',0));port=sock.getsockname()[1]
        env['MONETA_PORT']=str(port);base='http://127.0.0.1:'+str(port)
        server=subprocess.Popen([args.python,'app.py'],cwd=source,env=env,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
        try:
            deadline=time.monotonic()+15
            while True:
                if server.poll() is not None:raise RuntimeError('Clean server exited before startup')
                try:
                    status,root_body=http(base,'/')
                    if status==200:
                        assert b'RevenueWatch' in root_body and b'Moneta' not in root_body
                        break
                except (OSError,urllib.error.URLError):pass
                if time.monotonic()>deadline:raise RuntimeError('Clean server startup timed out')
                time.sleep(.1)
            status,body=http(base,'/logo-options');assert status==200 and b'RevenueWatch' in body
            status,body=http(base,'/logo-options/options.json');assert status==200 and len(json.loads(body))==5
            for option in json.loads(body):
                status,svg=http(base,'/logo-options/'+option['id']+'.svg');assert status==200 and b'<svg' in svg
            status,_=http(base,'/assets/branding/revenuewatch/index.html');assert status==404
            status,selected_body=http(base,'/logo-options/selected-logo.json');selected=json.loads(selected_body)
            assert status==200 and selected['selection']=='04A'
            status,selected_svg=http(base,'/assets/branding/revenuewatch/logo.svg');assert status==200 and b'<svg' in selected_svg
            status,source_svg=http(base,'/logo-options/observer-variations/04a-pure.svg');assert status==200 and selected_svg.strip()==source_svg.strip()
            status,root_body=http(base,'/');assert status==200 and b'class="brand-icon"' in root_body and b'rel="icon"' in root_body
            report['logo_gallery']={'options':5,'all_primary_svgs':200,'generic_html_still_blocked':404,'default_installed':True,'selected':'04A'}
            status,body=http(base,'/api/admob-analytics?months=24&metric=revenue');data=json.loads(body)
            assert status==200 and len(data['metrics'])==1 and len(data['metrics'][0]['points'])==24
            status,_=http(base,'/assets/js/core/api.js');assert status==200
            status,_=http(base,'/assets/platform/apple.svg');assert status==200
            status,body=http(base,'/api/analytics?period=12m&aggregation=m&metric=gross');assert status==503 and json.loads(body)['status']=='unavailable'
            status,body=http(base,'/api/transactions');assert status==200 and json.loads(body)['total']==0
            status,body=http(base,'/api/settings');assert status==200 and json.loads(body)['revenuecat']['configured'] is False
            status,_=http(base,'/api/settings/net-model',{'vat_percent':7,'store_fee_percent':12},base);assert status==200
            status,body=http(base,'/api/settings');model=json.loads(body)['net_model'];assert model['vat_percent']==7 and model['store_fee_percent']==12
            status,_=http(base,'/api/settings/net-model',{'vat_percent':19,'store_fee_percent':15},'https://evil.example');assert status==403
            report['http_smoke']={'revenuewatch_root_brand':True,'root':200,'admob_one_metric_24_points':200,'nested_es_module':200,'platform_svg':200,'missing_provider_key':503,'empty_transaction_index':200,'settings_save_readback':200,'foreign_origin_blocked':403}
            assert not (source/'.env').exists()
            report['result']='passed'
        finally:
            server.terminate()
            try:server.wait(timeout=10)
            except subprocess.TimeoutExpired:server.kill();server.wait()
    print(json.dumps(report,indent=2))
    return 0

if __name__=='__main__':raise SystemExit(main())
