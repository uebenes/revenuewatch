import type { APIRoute } from 'astro';
import { sitemap } from '../lib/seo-files.ts';
import type { Domain } from '../lib/urls.ts';

export function getStaticPaths() {
  return [{ params: { domain: 'de' } }, { params: { domain: 'org' } }];
}

export const GET: APIRoute = ({ params }) =>
  new Response(sitemap(params.domain as Domain), { headers: { 'Content-Type': 'application/xml; charset=utf-8' } });
