import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp,writeFile,readdir,rm} from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {needsDispatch,claimExternalAttempt} from './external-retry.mjs';
test('skip claimed hours before credentials, preserve external retry timing',async()=>{
 const dir=await mkdtemp(path.join(os.tmpdir(),'slot-check-'));
 try{
  const slot='2026-12-22T14';
  assert.equal(await needsDispatch(dir,slot,'gravity'),true);
  await writeFile(path.join(dir,slot),'started\n');
  for(const id of ['gravity','hero','iaa','external'])assert.equal(await needsDispatch(dir,slot,id),false);
  const next='2026-12-22T15';
  const due=t=>needsDispatch(dir,next,'external',t);
  assert.equal(await due(0),true);
  assert.deepEqual(await readdir(dir),[slot]);
  const first=await claimExternalAttempt(dir,next,0);
  await first.finish(false,1000);
  assert.equal(await due(45999),false);
  assert.equal(await due(46000),true);
  const retry=await claimExternalAttempt(dir,next,46000);
  assert.equal(retry.attempt,2);
  await retry.finish(true,47000);
  assert.equal(await due(200000),false);
  await writeFile(path.join(dir,'other.text'),'sending');
  assert.equal(await needsDispatch(dir,'other','external'),false);
 }finally{await rm(dir,{recursive:true,force:true});}
});
