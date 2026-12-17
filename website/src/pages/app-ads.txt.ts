import type { APIRoute } from 'astro';
import { appAds } from '../lib/seo-files.ts';

export const GET: APIRoute = () => new Response(appAds(), { headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
