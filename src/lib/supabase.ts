import { createClient } from '@supabase/supabase-js';
const url=import.meta.env.VITE_SUPABASE_URL as string|undefined;const key=import.meta.env.VITE_SUPABASE_ANON_KEY as string|undefined;
export const isConfigured=Boolean(url&&key);export const supabase=isConfigured?createClient(url!,key!):null;
export async function withPhotoUrls<T extends {property_photos?:Array<{storage_path?:string;url?:string}>}>(rows:T[]):Promise<T[]>{if(!supabase)return rows;return Promise.all(rows.map(async row=>({...row,property_photos:await Promise.all((row.property_photos||[]).map(async photo=>{if(!photo.storage_path)return photo;const{data}=await supabase!.storage.from('property-photos').createSignedUrl(photo.storage_path,3600);return{...photo,url:data?.signedUrl||''}}))})))}
