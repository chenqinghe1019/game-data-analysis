const attempted=new WeakSet();
export function authFailure(platform){
  const message=platform+'登录或安全验证未通过，请在专用浏览器确认登录';
  console.error('[AUTH] '+message);
  return new Error(message);
}
export async function waitReady(page,ready,platform,timeout){
  const challenge=page.getByText(/^(请完成安全验证|请完成验证|请扫码登录|扫码验证|请输入验证码|账号或密码错误|密码错误|登录已过期|请重新登录|登录失效|登录失败)$/).filter({visible:true}).first();
  const password=page.locator('input[type=password]:visible').first();
  const ta=platform==='数数';
  const expected=ta?ready.or(password):ready;
  await expected.or(challenge).first().waitFor({timeout});
  if(await challenge.isVisible()) throw authFailure(platform);
  if(await ready.first().isVisible()) return;
  if(!ta || new URL(page.url()).origin!=='https://ta-data.feiyu.com' || attempted.has(page)) throw authFailure(platform);
  // Only submit an existing browser autofill on the trusted site. Never read the password.
  const button=page.getByRole('button',{name:/^登\s*录$/});
  if(!await password.evaluate(el=>Boolean(el.value)) || !await button.isVisible()) throw authFailure(platform);
  attempted.add(page);
  try {
    await button.click({timeout:5000});
    await ready.or(challenge).first().waitFor({timeout});
    if(!await challenge.isVisible() && await ready.isVisible()) return;
  } catch {}
  throw authFailure(platform);
}
