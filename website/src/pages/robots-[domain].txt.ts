import type { APIRoute } from 'astro';
import { robots } from '../lib/seo-files.ts';
import type { Domain } from '../lib/urls.ts';

export function getStaticPaths() {
  return [{ params: { domain: 'de' } }, { params: { domain: 'org' } }];
}

export const GET: APIRoute = ({ params }) =>
  new Response(robots(params.domain as Domain), { headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
