import test from 'node:test';
import assert from 'node:assert/strict';
import {mkdtemp,writeFile,rm} from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import {checkWecomConnection} from './wecom-connection.mjs';

test('connection checks are read-only and never expose raw CLI authorization or errors',async()=>{
  const directory=await mkdtemp(path.join(os.tmpdir(),'wecom-connection-test-'));
  const config=path.join(directory,'config.json');
  try {
    await writeFile(path.join(directory,'wecom-doc-sync.json'),JSON.stringify({enabled:true,docid:'test-doc',sheet:'target'}));
    for(const mode of ['success','missing','unauthorized','auth-error','api-error','mismatch','malformed','timeout','cell-error','truncated']) {
      const calls=[];
      const invoke=async(node,cli,args)=>{
        calls.push(args);
        if(args[0]==='--version') {
          if(mode==='missing') throw new Error('secret-version-path');
          return 'wecom-cli 1.3.4';
        }
        if(args[0]==='auth') {
          if(mode==='auth-error') throw new Error('secret-token');
          return 'Status: '+(mode==='unauthorized'?'unauthorized':'authorized')+'\nBot ID: secret-bot\n';
        }
        if(mode==='timeout') throw new Error('secret-url');
        if(mode==='malformed') return 'secret-invalid-json';
        if(args[1]==='cells') return JSON.stringify(mode==='cell-error'?{error:{message:'secret-cell-error'}}:
          {actual_range:'C18:D18',cells:[[{value:'日期'},{value:'小时'}]],truncated:mode==='truncated'});
        return JSON.stringify(mode==='api-error'?{errcode:640008,errmsg:'secret-api-error'}:
          {sheets:[{sheet_id:mode==='mismatch'?'other':'target',name:'分时数据维度'}]});
      };
      const status=await checkWecomConnection(config,{invoke});
      assert.ok(!JSON.stringify(status).includes('secret'));
      assert.ok(calls.every(args=>args[0]==='--version' || args.join(' ')==='auth show' ||
        ['sheet workbook get','sheet cells get'].includes(args.slice(0,3).join(' '))));
      if(mode==='success') assert.equal(status.document,'readable');
      if(mode==='missing') assert.equal(status.cli,'unavailable');
      if(mode==='unauthorized') assert.equal(status.authorization,'required');
      if(mode==='auth-error') assert.equal(status.authorization,'unknown');
      if(mode==='mismatch') assert.equal(status.document,'mismatch');
      if(['api-error','malformed','timeout','cell-error','truncated'].includes(mode)) assert.equal(status.document,'failed');
    }
    await rm(path.join(directory,'wecom-doc-sync.json'));
    const calls=[];
    const status=await checkWecomConnection(config,{invoke:async(node,cli,args)=>{
      calls.push(args); return args[0]==='auth'?'Status: authorized':'wecom-cli 1.3.4';
    }});
    assert.equal(status.document,'unconfigured');
    assert.equal(calls.length,2);
  } finally { await rm(directory,{recursive:true,force:true}); }
});
