export const WATERMARK_VERSION = 'bm-immobilier-logo-v1';
export const WATERMARK_LOGO_URL = '/bm-immobilier-logo.png';
const MAX_LOGO_FRACTION = 0.34;
const LOGO_OPACITY = 0.45;
const MAX_OUTPUT_EDGE = 2560;

type DecodedImage={source:CanvasImageSource;width:number;height:number;close:()=>void};
async function decodeImage(blob:Blob):Promise<DecodedImage>{
  if(typeof createImageBitmap==='function'){const bitmap=await createImageBitmap(blob);return{source:bitmap,width:bitmap.width,height:bitmap.height,close:()=>bitmap.close()}}
  const url=URL.createObjectURL(blob);const image=new Image();try{await new Promise<void>((resolve,reject)=>{image.onload=()=>resolve();image.onerror=()=>reject(new Error('Impossible de lire cette image sur cet appareil.'));image.src=url});return{source:image,width:image.naturalWidth,height:image.naturalHeight,close:()=>URL.revokeObjectURL(url)}}catch(error){URL.revokeObjectURL(url);throw error}
}
// Keep the decoded logo alive for the page lifetime: closing a cached ImageBitmap
// detaches it, so subsequent drawImage calls fail even though the cache is present.
let cachedLogo:Promise<DecodedImage>|undefined;
function getLogo():Promise<DecodedImage>{
 if(!cachedLogo)cachedLogo=fetch(WATERMARK_LOGO_URL,{cache:'force-cache'}).then(response=>{if(!response.ok)throw new Error('Le logo officiel BM-IMMOBILIER est introuvable.');return response.blob()}).then(decodeImage);
 return cachedLogo;
}
/** Center the unchanged logo, sized against the shorter edge so its proportions
 * and recognizability stay consistent on portrait, landscape, and square photos. */
export function getWatermarkPlacement(photoWidth:number,photoHeight:number,logoWidth:number,logoHeight:number){
 const scale=Math.min(1,Math.min(photoWidth,photoHeight)*MAX_LOGO_FRACTION/Math.max(logoWidth,logoHeight));
 const width=logoWidth*scale,height=logoHeight*scale;
 return{x:(photoWidth-width)/2,y:(photoHeight-height)/2,width,height};
}
function canvasBlob(canvas:HTMLCanvasElement):Promise<Blob>{return new Promise((resolve,reject)=>canvas.toBlob(blob=>blob?resolve(blob):reject(new Error('Impossible d’optimiser la photographie.')),'image/webp',0.92))}
export async function makeWatermarkedWebp(source:Blob):Promise<Blob>{
 if(!['image/jpeg','image/png','image/webp'].includes(source.type))throw new Error('Format photo non accepté.');
 const photo=await decodeImage(source);
 try{
  const logo=await getLogo();
  const canvas=document.createElement('canvas'),resize=Math.min(1,MAX_OUTPUT_EDGE/Math.max(photo.width,photo.height));
  canvas.width=Math.max(1,Math.round(photo.width*resize));canvas.height=Math.max(1,Math.round(photo.height*resize));
  const ctx=canvas.getContext('2d');if(!ctx)throw new Error('Le traitement photo n’est pas pris en charge par ce navigateur.');
  ctx.drawImage(photo.source,0,0,canvas.width,canvas.height);
  const placement=getWatermarkPlacement(canvas.width,canvas.height,logo.width,logo.height);
  ctx.save();ctx.globalAlpha=LOGO_OPACITY;ctx.drawImage(logo.source,placement.x,placement.y,placement.width,placement.height);ctx.restore();
  return await canvasBlob(canvas);
 }finally{photo.close()}
}
export function imageExtension(file:Blob):string{return file.type==='image/png'?'png':file.type==='image/webp'?'webp':'jpg'}
