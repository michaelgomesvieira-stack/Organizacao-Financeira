const allowed=new Set(["PETR4","VALE3","MGLU3","ITUB4"]);
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json"};
const reply=(value:unknown,status=200)=>new Response(JSON.stringify(value),{status,headers:cors});
const cache=new Map<string,{at:number,value:unknown}>();
Deno.serve(async req=>{
 if(req.method==="OPTIONS")return new Response(null,{status:204,headers:cors});
 if(req.method!=="POST")return reply({error:"method"},405);
 try{
  const auth=req.headers.get("Authorization");
  if(!auth?.startsWith("Bearer "))return reply({error:"auth"},401);
  const verified=await fetch(Deno.env.get("SUPABASE_URL")+"/auth/v1/user",{headers:{Authorization:auth,apikey:Deno.env.get("SUPABASE_ANON_KEY")||""},signal:AbortSignal.timeout(8000)});
  if(!verified.ok)return reply({error:"auth"},401);
  const user=await verified.json();if(!user.id)return reply({error:"auth"},401);
  const raw=await req.text();if(raw.length>128)return reply({error:"body"},400);
  const ticker=JSON.parse(raw)?.ticker;
  if(typeof ticker!=="string"||!allowed.has(ticker))return reply({error:"unsupported"},400);
  const old=cache.get(ticker);if(old&&Date.now()-old.at<60000)return reply(old.value);
  const result=await fetch("https://brapi.dev/api/quote/"+ticker,{signal:AbortSignal.timeout(8000)});
  if(!result.ok)return reply({error:"provider"},502);
  const q=(await result.json()).results?.[0];
  if(q?.symbol!==ticker||q.currency!=="BRL"||!Number.isFinite(q.regularMarketPrice)||q.regularMarketPrice<=0||!Number.isFinite(Date.parse(q.regularMarketTime)))return reply({error:"quote"},502);
  const value={symbol:ticker,currency:q.currency,regularMarketPrice:q.regularMarketPrice,regularMarketTime:q.regularMarketTime};
  cache.set(ticker,{at:Date.now(),value});return reply(value);
 }catch{return reply({error:"unavailable"},502)}
});