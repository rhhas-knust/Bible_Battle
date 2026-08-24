const hasConfig = !SUPABASE_URL.startsWith("PASTE_") && !SUPABASE_ANON_KEY.startsWith("PASTE_");
const sb = hasConfig ? window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY) : null;

const state = {
  roomId:null, room:null, player:null, players:[], questions:[], current:0,
  score:0, answered:false, startedAt:null, timer:null, channel:null
};

const $ = id => document.getElementById(id);
function show(id){document.querySelectorAll(".screen").forEach(s=>s.classList.remove("active"));$(id).classList.add("active")}
function esc(s){return String(s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#039;"}[c]))}
function configError(){return "Add your Supabase URL and publishable/anon key in js/config.js first."}
function randomCode(){return Math.random().toString(36).slice(2,7).toUpperCase()}
function sample(arr,n){return [...arr].sort(()=>Math.random()-.5).slice(0,n)}

$("showCreate").onclick=()=>show("create");
$("showJoin").onclick=()=>show("join");
document.querySelectorAll(".back").forEach(b=>b.onclick=()=>show(b.dataset.screen));

$("createRoom").onclick=async()=>{
  $("createError").textContent="";
  if(!sb){$("createError").textContent=configError();return}
  const name=$("hostName").value.trim();
  if(!name){$("createError").textContent="Enter your name.";return}
  const roomCode=randomCode();
  const cfg={title:$("title").value.trim()||"Bible Battle",topic:$("topic").value.trim()||"General Bible Knowledge",
    question_count:+$("questionCount").value,duration:+$("duration").value,difficulty:$("difficulty").value};
  const {data,error}=await sb.from("rooms").insert({room_code:roomCode,host_name:name,status:"lobby",config:cfg}).select().single();
  if(error){$("createError").textContent=error.message;return}
  state.roomId=data.id; state.room=data; state.player={name,is_host:true,score:0,answered:0};
  const joined=await joinPlayer(data.id,name,true);
  if(!joined)return;
  await setupChannel();
  renderLobby(); show("lobby");
};

$("joinRoom").onclick=async()=>{
  $("joinError").textContent="";
  if(!sb){$("joinError").textContent=configError();return}
  const name=$("playerName").value.trim(), code=$("roomCode").value.trim().toUpperCase();
  if(!name||!code){$("joinError").textContent="Enter your name and room code.";return}
  const {data,error}=await sb.from("rooms").select("*").eq("room_code",code).single();
  if(error||!data){$("joinError").textContent="Room not found.";return}
  if(data.status!=="lobby"){$("joinError").textContent="That competition has already started.";return}
  state.roomId=data.id;state.room=data;state.player={name,is_host:false,score:0,answered:0};
  const joined=await joinPlayer(data.id,name,false);
  if(!joined)return;
  await setupChannel();renderLobby();show("lobby");
};

async function joinPlayer(roomId,name,isHost){
  const {data,error}=await sb.from("players").insert({room_id:roomId,name,is_host:isHost,score:0,answered:0}).select().single();
  if(error){alert(error.message);return false}
  state.player=data;await loadPlayers();return true;
}
async function loadPlayers(){
  const {data}=await sb.from("players").select("*").eq("room_id",state.roomId).order("score",{ascending:false});
  state.players=data||[];renderPlayers();
}
async function setupChannel(){
  state.channel=sb.channel("room-"+state.roomId)
    .on("postgres_changes",{event:"*",schema:"public",table:"players",filter:"room_id=eq."+state.roomId},async()=>{await loadPlayers();if(document.getElementById("quiz").classList.contains("active"))renderLiveBoard()})
    .on("postgres_changes",{event:"UPDATE",schema:"public",table:"rooms",filter:"id=eq."+state.roomId},async payload=>{
      state.room=payload.new;
      if(payload.new.status==="started" && !document.getElementById("quiz").classList.contains("active")) await startQuiz();
      if(payload.new.status==="finished") finish();
    }).subscribe();
}
function renderLobby(){
  $("lobbyCode").textContent=state.room.room_code;
  $("lobbyTitle").textContent=state.room.config?.title||"Bible Battle";
  const c=state.room.config||{};$("lobbyInfo").textContent=`${c.topic} • ${c.question_count} questions • ${c.duration/60} minutes`;
  $("startBattle").classList.toggle("hidden",!state.player.is_host);
  $("lobbyStatus").textContent=state.player.is_host?"You're the host. Start when everyone is ready.":"Waiting for the host to start…";
}
function renderPlayers(){
  $("playerList").innerHTML=state.players.map(p=>`<div class="player">👤 ${esc(p.name)} ${p.is_host?"⭐ Host":""}</div>`).join("");
}
$("startBattle").onclick=async()=>{
  const questions=await getQuestions();
  if(!questions.length){$("lobbyStatus").textContent="No questions found. Add questions to the database first.";return}
  state.questions=questions;
  const startAt=new Date(Date.now()+3000).toISOString();
  const {error}=await sb.from("rooms").update({status:"started",started_at:startAt}).eq("id",state.roomId);
  if(error)$("lobbyStatus").textContent=error.message;
};
async function getQuestions(){
  const c=state.room.config||{};
  const {data,error}=await sb.from("questions").select("*").eq("topic",c.topic).eq("difficulty",c.difficulty);
  if(error){console.error(error);return []}
  return sample(data||[],Math.min(c.question_count,(data||[]).length));
}
async function startQuiz(){
  state.questions=await getQuestions();
  if(!state.questions.length){alert("No questions available for this topic/difficulty.");return}
  state.current=0;state.score=0;state.answered=false;
  state.startedAt=Date.now()+3000;show("quiz");renderQuestion();startTimer();
}
function startTimer(){
  clearInterval(state.timer);const end=Date.parse(state.room.started_at)+((state.room.config?.duration||300)*1000);
  state.timer=setInterval(()=>{const left=Math.max(0,end-Date.now());$("timer").textContent=formatTime(left);if(left<=0){clearInterval(state.timer);finish()}},250);
}
function formatTime(ms){const s=Math.ceil(ms/1000);return String(Math.floor(s/60)).padStart(2,"0")+":"+String(s%60).padStart(2,"0")}
function renderQuestion(){
  const q=state.questions[state.current];if(!q)return finish();
  state.answered=false;$("questionNumber").textContent=`Question ${state.current+1} / ${state.questions.length}`;
  $("quizTitle").textContent=state.room.config?.title||"Bible Battle";
  $("questionText").textContent=q.question;$("progressBar").style.width=((state.current/state.questions.length)*100)+"%";
  const opts=sample(q.options,4); // options stored as an array
  $("answers").innerHTML=opts.map((o,i)=>`<button class="answer" data-i="${i}">${String.fromCharCode(65+i)}. ${esc(o)}</button>`).join("");
  document.querySelectorAll(".answer").forEach((b,i)=>b.onclick=()=>answer(i,opts));
  $("nextQuestion").classList.add("hidden");$("score").textContent=`Score: ${state.score}`;
  renderLiveBoard();
}
async function answer(index,opts){
  if(state.answered)return;state.answered=true;
  const q=state.questions[state.current], chosen=opts[index], correct=chosen===q.answer;
  if(correct){state.score++;state.player.score=state.score;state.player.answered=(state.player.answered||0)+1}
  else state.player.answered=(state.player.answered||0)+1;
  document.querySelectorAll(".answer").forEach((b,i)=>{b.disabled=true;if(opts[i]===q.answer)b.classList.add("correct");if(i===index&&!correct)b.classList.add("wrong")});
  $("score").textContent=`Score: ${state.score}`;
  await sb.from("players").update({score:state.player.score,answered:state.player.answered}).eq("id",state.player.id);
  $("nextQuestion").classList.remove("hidden");
}
$("nextQuestion").onclick=()=>{state.current++;renderQuestion()};
function renderLiveBoard(){
  $("liveBoard").innerHTML=state.players.map((p,i)=>`<div class="rank ${p.id===state.player?.id?"me":""}"><span>${i+1}. ${esc(p.name)}</span><b>${p.score}</b></div>`).join("");
}
async function finish(){
  if(document.getElementById("results").classList.contains("active"))return;
  clearInterval(state.timer);
  if(sb&&state.player)await sb.from("players").update({score:state.score}).eq("id",state.player.id);
  await loadPlayers();show("results");
  const max=state.questions.length||state.room?.config?.question_count||0;
  $("myResult").innerHTML=`<div class="brand">🎯</div><h2>${state.score}/${max}</h2><p>${max?Math.round(state.score/max*100):0}%</p>`;
  $("finalBoard").innerHTML=state.players.map((p,i)=>`<div class="rank ${p.id===state.player?.id?"me":""}"><span>${i===0?"🥇":i===1?"🥈":i===2?"🥉":(i+1)+". "} ${esc(p.name)}</span><b>${p.score}</b></div>`).join("");
  if(state.player?.is_host)await sb.from("rooms").update({status:"finished"}).eq("id",state.roomId);
}
