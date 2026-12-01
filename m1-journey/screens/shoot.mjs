import {createRequire} from 'module'; import {execSync} from 'child_process';
const require=createRequire(import.meta.url);
const {chromium}=require(execSync('npm root -g').toString().trim()+'/playwright');
const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1500,height:1000},deviceScaleFactor:2});
const errs=[]; p.on('pageerror',e=>errs.push(e.message)); p.on('requestfailed',r=>errs.push('REQFAIL '+r.url()));
await p.goto('file://'+process.cwd()+'/screens.html'); await p.evaluate(()=>document.fonts.ready); await p.waitForTimeout(400);
const ids=await p.$$eval('section.board',s=>s.map(x=>x.id));
execSync('mkdir -p png');
for(const id of ids){ await p.locator('#'+id).screenshot({path:`png/${id}.png`,animations:'disabled'}); }
console.log(ids.join(' ')); console.log('errors',errs);
await b.close();
