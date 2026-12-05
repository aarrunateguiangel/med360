'use strict';
const CATS=['Anatomía humana','Fisiología humana','Histología y embriología','Casos clínicos educativos','Preparación para exámenes','Investigación científica','Recursos académicos'];
const C=window.MED360_CONFIG||{};
let clientPromise;
function getClient(){
 if(!C.supabaseUrl||!C.supabaseKey) return Promise.reject(new Error('Comunidad pendiente de conectar a Supabase. Los materiales académicos ya están disponibles.'));
 if(!clientPromise) clientPromise=import('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm').then(m=>m.createClient(C.supabaseUrl,C.supabaseKey)).catch(e=>{clientPromise=null;throw new Error('No se pudo cargar la conexión de la comunidad.');});
 return clientPromise;
}
const result=r=>{if(r.error)throw Error(r.error.message);return r.data};
async function medApi(path,body){
 const [route,query='']=path.split('?');const q=new URLSearchParams(query);
 if(route==='config')return {youtube:C.youtube||'',categories:CATS};
 if(route==='me'&&(!C.supabaseUrl||!C.supabaseKey))return {user:null};
 const sb=await getClient();
 if(route==='me'){
  const {session}=result(await sb.auth.getSession());if(!session)return {user:null};
  const {user:u}=result(await sb.auth.getUser()); if(!u)return {user:null};
  const admin=result(await sb.rpc('med_is_admin'));
  return {user:{id:u.id,name:u.user_metadata.alias||'Estudiante',role:admin?'admin':'student'}};
 }
 if(route==='register'){
  const alias=String(body.alias||'').trim();if(alias.length<3||alias.length>40)throw Error('Escribe un alias de 3 a 40 caracteres.');
  const data=result(await sb.auth.signUp({email:body.name.trim(),password:body.password,options:{data:{alias},emailRedirectTo:location.origin+location.pathname}}));
  if(!data.session)throw Error('Cuenta creada. Confirma tu correo y después inicia sesión.');return {ok:true};
 }
 if(route==='login'){result(await sb.auth.signInWithPassword({email:body.name.trim(),password:body.password}));return {ok:true};}
 if(route==='logout'){result(await sb.auth.signOut());return {ok:true};}
 if(route==='posts'&&!body){let req=sb.from('med_posts').select('id,kind,category,parent,title,body,created,name').eq('kind',q.get('kind')||'forum').eq('hidden',false).order('id',{ascending:false}).limit(150);if(q.get('category'))req=req.eq('category',q.get('category'));if(q.get('parent'))req=req.eq('parent',q.get('parent'));return {posts:result(await req)};}
 if(route==='posts'&&body){const {user:u}=result(await sb.auth.getUser());if(!u)throw Error('Inicia sesión para participar.');const post={author:u.id,kind:body.kind,category:body.category,parent:body.parent||null,title:body.kind==='forum'?String(body.title||'').trim():'',body:String(body.body||'').trim()};const rows=result(await sb.from('med_posts').insert(post).select('id'));return {ok:true,id:rows[0].id};}
 if(route==='report'){const {user:u}=result(await sb.auth.getUser());if(!u)throw Error('Inicia sesión.');result(await sb.from('med_reports').insert({reporter:u.id,post_id:body.id,reason:body.reason.trim().slice(0,300)}));return {ok:true};}
 if(route==='reports'){const rows=result(await sb.from('med_reports').select('post_id,reason,med_posts(body,hidden)').order('id',{ascending:false}).limit(100));return {reports:rows.filter(x=>x.med_posts&&!x.med_posts.hidden).map(x=>({post_id:x.post_id,reason:x.reason,body:x.med_posts.body}))};}
 if(route==='hide'){result(await sb.rpc('med_hide_post',{target_id:body.id}));return {ok:true};}
 throw Error('Operación no disponible.');
}
