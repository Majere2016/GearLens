// Original vector artwork. Run with Node and sharp to regenerate native TGA icons.
const fs=require('fs')
const defs='<defs><linearGradient id="g" x2="0.6" y2="1"><stop stop-color="#fff2b8"/><stop offset=".4" stop-color="#e9b967"/><stop offset=".58" stop-color="#fff3b7"/><stop offset="1" stop-color="#bc7c38"/></linearGradient><linearGradient id="b" x2=".5" y2="1"><stop stop-color="#a2fafa"/><stop offset="1" stop-color="#386ea9"/></linearGradient></defs>'
const sword='<path d="M9 6L16 8 44 39 38 45 9 15Z" fill="url(#g)" stroke="#a17846"/><path d="M12 11L39 41" stroke="#755235" stroke-width="2"/><path d="M25 42L42 25 46 27 27 46Z" fill="#ffcf75"/><path d="M37 38L54 55" stroke="#fff2bd" stroke-width="5"/>'
const icons={
 logo:'<path d="M32 2L57 32 32 62 7 32Z" stroke="url(#g)" stroke-width="2" fill="#13283b"/><circle cx="32" cy="32" r="19" fill="none" stroke="url(#g)" stroke-width="2"/><path d="M32 4L38 25 63 30 38 37 32 60 26 37 1 30 26 25Z" fill="url(#g)"/><path d="M32 15L42 31 32 48 22 31Z" fill="#19354b"/><path d="M32 21L38 31 32 42 26 31Z" fill="url(#b)"/><path d="M32 21V41L26 31Z" fill="#bcfff5"/>',
 check:'<path d="M11 33L27 47 54 15" fill="none" stroke="#69edbf" stroke-width="8"/>',
 tank:'<path d="M32 4L57 13 54 38Q51 50 32 61Q13 50 10 38L7 13Z" fill="#4079ac" stroke="url(#g)" stroke-width="4"/><path d="M32 12V52Q49 40 47 35L49 18Z" fill="url(#b)"/><path d="M32 14V53M14 27H50" stroke="url(#g)" stroke-width="3"/>',
 heal:'<path d="M22 5H42L41 21 57 20V40L41 39 42 57H22L23 39 6 40V20L23 21Z" fill="url(#g)" stroke="#fad98e" stroke-width="2"/><path d="M32 9L37 25 55 30 37 35 32 53 27 35 9 30 27 25Z" fill="#25ac8a"/><path d="M32 18L39 30 32 42 25 30Z" fill="#c1fff0"/>',
 caster:sword+'<g transform="translate(64 0) scale(-1 1)">'+sword+'</g>'
}
const svg=s=>'<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">'+defs+s+'</svg>'
module.exports=Object.fromEntries(Object.entries(icons).map(([k,s])=>[k,svg(s)]))
if(require.main===module) for(const [name,icon] of Object.entries(module.exports)) {
 require('sharp')(Buffer.from(icon)).ensureAlpha().raw().toBuffer().then(pixels=>{
   const header=Buffer.alloc(18)
   header[2]=2; header[12]=header[14]=64; header[16]=32; header[17]=8
   const buffer=Buffer.alloc(pixels.length)
   for(let y=0;y<64;y++) for(let x=0;x<64;x++) for(let c=0;c<4;c++)
     buffer[4*(y*64+x)+c]=pixels[4*((63-y)*64+x)+[2,1,0,3][c]]
   fs.writeFileSync('GearLens/Art/'+name+'.tga',Buffer.concat([header,buffer]))
 })
}
