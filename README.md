# 📖 Bible Battle V2

A realtime multiplayer Bible competition web app for small groups of friends.

The current starter uses:

- HTML
- CSS
- Vanilla JavaScript
- Supabase Database
- Supabase Realtime
- Any static host (Vercel, Netlify, GitHub Pages, etc.)

## What is already included

- Create a competition room
- Automatic room code
- Join by room code
- Host/player roles
- Lobby with live player list
- Host-controlled start
- Shared competition start timestamp
- Countdown timer
- Questions loaded from Supabase
- Topic + difficulty filtering
- Score updates
- Realtime leaderboard
- Final ranking
- Mobile-friendly interface
- Sample Bible questions

## 1. Create your Supabase project

1. Go to https://supabase.com/
2. Create an account.
3. Create a new project.
4. Wait for the project to finish provisioning.
5. Open **SQL Editor**.
6. Open `supabase/schema.sql` from this project.
7. Copy the entire SQL file into Supabase SQL Editor and run it.
8. Then open `supabase/sample_questions.sql` and run it.

The sample questions are only a starting point. Add your own questions later.

## 2. Get your Supabase keys

In Supabase, open your project's API settings.

Copy:

- Project URL
- Publishable key (or legacy anon key)

Open:

`js/config.js`

Replace:

```js
const SUPABASE_URL = "PASTE_YOUR_SUPABASE_PROJECT_URL_HERE";
const SUPABASE_ANON_KEY = "PASTE_YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY_HERE";
```

with your actual values.

### IMPORTANT

Never put the Supabase `service_role`/secret key in this project.

The browser should only use the publishable/anon key.

## 3. Test locally

Do not simply double-click `index.html` if your browser blocks local module/network behaviour.

The easiest method is VS Code + Live Server.

1. Install VS Code.
2. Install the **Live Server** extension.
3. Open this project folder.
4. Right-click `index.html`.
5. Choose **Open with Live Server**.
6. Open the local address in your browser.

Test with two browser tabs:

- Tab 1: Create Competition
- Tab 2: Join Competition
- Use the generated room code.
- Enter two different names.
- Start the competition from the host tab.

If both tabs update, Supabase Realtime is working.

## 4. Add your own questions

Questions live in the Supabase `questions` table.

Required fields:

- `topic`
- `difficulty`
- `book`
- `chapter`
- `question`
- `options`
- `answer`
- `reference`

Example:

```sql
insert into questions
(topic,difficulty,book,chapter,question,options,answer,reference)
values
(
  'John 1-5',
  'Medium',
  'John',
  2,
  'What miracle did Jesus perform at Cana?',
  '["He turned water into wine","He healed a blind man","He fed five thousand","He calmed a storm"]',
  'He turned water into wine',
  'John 2:1-11'
);
```

### Important

The topic selected in the Create Competition screen must exactly match the `topic` stored in the questions.

For example:

`John 1-5`

is different from:

`John 1–5`

because the dash characters are different.

## 5. Deploy it

### Recommended easy option: Vercel

1. Create a GitHub repository.
2. Upload this project.
3. Go to https://vercel.com/
4. Sign in with GitHub.
5. Import the repository.
6. Deploy.

No special build command is required.

The site is static, so Vercel can serve it directly.

### Alternative hosts

You can also use:

- Netlify
- GitHub Pages
- Cloudflare Pages

The Supabase project remains your realtime backend.

## 6. Current limitations

This is a V2 starter, not the final production system.

### Authentication

There is currently no account system.

Players identify themselves by a nickname.

### Security

The SQL policies intentionally allow public prototype access.

That makes development easy, but it is NOT suitable for a large public competition without tightening the security rules.

### Question security

Because questions are currently read by the browser, a technically minded player could inspect the network/database and potentially discover answers.

For a serious competition, move answer validation to a trusted backend/Edge Function.

### Host security

The current prototype identifies the host using the player record.

A production version should use authenticated host sessions or a secure host token.

### Timer

The timer uses the room's shared `started_at` timestamp, which is much better than using each player's local start time.

For a highly competitive environment, server-side answer timestamps and scoring should be added.

## 7. Recommended V3 features

After this works, the next upgrade should include:

- Bible book selector
- Chapter range selector
- Topic management
- Question management dashboard
- Import questions from CSV/JSON
- Host dashboard
- Secure host controls
- Player reconnect support
- Prevent duplicate names
- Server-side answer validation
- Server-side timing
- Speed bonus
- Streaks
- Question explanations
- Bible references after answers
- Competition history
- Persistent player profiles
- Personal statistics
- Global leaderboard
- Public/private competitions
- Competition room expiry
- Better anti-cheating controls
- Admin question editor
- Custom Bible versions where licensing permits
- Sound effects
- Confetti and animations

## 8. Suggested competition format

For a fun 5-person ACONSU-style competition:

- 20 questions
- 5 minutes
- Medium difficulty
- Same question pool for everybody
- 1 point per correct answer
- Optional speed bonus later
- Live leaderboard hidden or visible depending on your preference

## 9. Project structure

```text
bible-battle-v2/
│
├── index.html
├── README.md
│
├── css/
│   └── style.css
│
├── js/
│   ├── app.js
│   └── config.js
│
└── supabase/
    ├── schema.sql
    └── sample_questions.sql
```

## 10. Before sharing with friends

Do this checklist:

- [ ] Create Supabase project
- [ ] Run `schema.sql`
- [ ] Run `sample_questions.sql`
- [ ] Add Supabase URL to `js/config.js`
- [ ] Add publishable/anon key to `js/config.js`
- [ ] Test Create Room
- [ ] Test Join Room
- [ ] Test realtime player list
- [ ] Test Start Battle
- [ ] Test timer
- [ ] Test scoring
- [ ] Test final leaderboard
- [ ] Add your own Bible questions
- [ ] Deploy to Vercel/Netlify/GitHub Pages
- [ ] Send the website link to your friends

## Have fun 🌝

This starter is deliberately simple so you can understand and extend it.

The goal is to get the first real Bible Battle online quickly, then progressively turn it into a polished competition platform.
