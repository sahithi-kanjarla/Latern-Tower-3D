// Uploads a photo or voice note for a lantern, after checking the maker's device key.
// Keeps the whole project under the free storage limit. Deployed with "verify JWT" off:
// it checks the lantern's device key itself.
const URL_ = Deno.env.get('SUPABASE_URL')!;
const SR = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const CAP = 900 * 1024 * 1024;      // stop new uploads at 900 MB (free plan has 1 GB)
const PER_LANTERN = 60;             // files per lantern
const LIMIT: Record<string, number> = { image: 1_500_000, audio: 4_000_000 };
const EXT: Record<string, string> = { 'image/jpeg': 'jpg', 'image/webp': 'webp', 'image/png': 'png', 'audio/webm': 'webm', 'audio/ogg': 'ogg', 'audio/mpeg': 'mp3', 'audio/mp4': 'm4a', 'audio/aac': 'aac', 'audio/wav': 'wav', 'audio/x-m4a': 'm4a' };
const cors = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type', 'Access-Control-Allow-Methods': 'POST, OPTIONS' };
const out = (status: number, body: unknown) => new Response(JSON.stringify(body), { status, headers: { ...cors, 'Content-Type': 'application/json' } });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  if (req.method !== 'POST') return out(405, { error: 'POST only' });
  try {
    const form = await req.formData();
    const id = String(form.get('id') || ''), key = String(form.get('key') || '');
    const file = form.get('file');
    if (!/^[a-z0-9]{8}$/.test(id) || key.length < 32 || !(file instanceof File)) return out(400, { error: 'Missing lantern, key or file.' });
    const type = (file.type || '').split(';')[0].trim().toLowerCase();
    const ext = EXT[type];
    if (!ext) return out(415, { error: 'Only photos and audio can be uploaded.' });
    const kind = type.startsWith('image/') ? 'image' : 'audio';
    if (file.size > LIMIT[kind]) return out(413, { error: kind === 'image' ? 'That photo is too big.' : 'That voice note is too long. Keep it under 3 minutes.' });
    const chk = await fetch(`${URL_}/rest/v1/rpc/media_check`, { method: 'POST', headers: { apikey: SR, Authorization: `Bearer ${SR}`, 'Content-Type': 'application/json' }, body: JSON.stringify({ p_id: id, p_key: key }) });
    if (!chk.ok) return out(500, { error: 'Could not check this lantern.' });
    const c = await chk.json();
    if (!c.owner) return out(403, { error: 'You can only add to lanterns you made.' });
    if (Number(c.total) + file.size > CAP) return out(507, { error: 'full', message: 'The tower is full for now. Letters and links still work.' });
    if (Number(c.mine) >= PER_LANTERN) return out(429, { error: 'This lantern has as many photos and voice notes as it can hold.' });
    const name = `${id}/${crypto.randomUUID()}.${ext}`;
    const bytes = new Uint8Array(await file.arrayBuffer());
    const up = await fetch(`${URL_}/storage/v1/object/media/${name}`, { method: 'POST', headers: { apikey: SR, Authorization: `Bearer ${SR}`, 'Content-Type': type, 'Cache-Control': 'max-age=31536000' }, body: bytes });
    if (!up.ok) return out(502, { error: 'Upload failed. Please try again.' });
    return out(200, { url: `${URL_}/storage/v1/object/public/media/${name}` });
  } catch (_e) {
    return out(500, { error: 'Upload failed. Please try again.' });
  }
});
