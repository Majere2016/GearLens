const fs=require('fs')
const read=f=>fs.readFileSync(f,'utf8')
const lua=['GearLens/Model','GearLens/Planner','GearLens/Targets','GearLens/View','preview/Fixtures']
const code='local GL={}\n'+lua.map(f=>'do local function chunk(...)\n'+read(f+'.lua')+'\nend chunk("GearLens", GL) end\n').join('')+read('preview/Browser.lua')
const vm=read('node_modules/fengari-web/dist/fengari-web.js').replace(/\/\/# sourceMappingURL=.*$/gm,'')
const license=['fengari','fengari-web','fengari-interop','sprintf-js'].map(mod=>{
  const dir='node_modules/'+mod
  const file=fs.readdirSync(dir).find(f=>/^license/i.test(f))
  if(!file) throw new Error('License not found for '+mod)
  return mod+'\n'+read(dir+'/'+file)
}).join('\n')
const values={__VALLEY__:fs.readFileSync('preview/valley.webp').toString('base64'),__ART__:JSON.stringify(require('./art.cjs')),
 __VM__:'/*'+license+'*/\n'+vm,__LUA__:JSON.stringify(code),__ICONS__:read('preview/icons.js')}
fs.mkdirSync('dist',{recursive:true})
fs.writeFileSync('dist/GearLens.html',read('preview/index.html').replace(/__(?:VALLEY|VM|LUA|ICONS|ART)__/g,k=>values[k]))
