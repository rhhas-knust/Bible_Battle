# ðŸ“– Bible Battle V2

A realtime multiplayer Bible competition web app for small groups of friends.

## Bible Battle V3

Bible Battle is a static HTML/CSS/vanilla JavaScript multiplayer Scripture competition backed by Supabase Realtime. It includes host and player rooms, a shared server timestamp countdown, deterministic question pools, live rankings, final results, streak scoring, a question bank, and a PDF import review step.

## Features

- Competition setup: title, book, chapter range, topic, difficulty, question count, time limit, and randomisation.
- Realtime room creation, lobby presence, host-controlled start, reconnect status, and final rankings.
- One shared question snapshot for every player in a room.
- Score, accuracy, streaks, Scripture references, and optional explanations after each answer.
- Question bank search/filter and delete controls.
- PDF extraction foundation for numbered questions, A-D options, answer letters, and references. Every parsed item is editable in a review screen before import.
- Responsive layout and HASTECH Solutions branding.

## Supabase setup

1. Create a Supabase project and open **SQL Editor**.
2. Run `supabase/schema.sql`. It is additive for a V2 database; if an old database contains duplicate player names in one room, remove those duplicates before the unique index is created.
3. Run `supabase/sample_questions.sql`.
4. Copy the Project URL and publishable/legacy anon key into `js/config.js`.
5. Never put a `service_role` or secret key in browser code.

The SQL enables Realtime for `rooms` and `players`. The included policies are intentionally open for a prototype. Replace them with authenticated policies before public use.

## Local testing

Serve the folder over HTTP with VS Code Live Server or any static server. Do not rely on `file://`, because the PDF module and Supabase requests need an HTTP origin.

Use two browser tabs:

1. Create a room using the default topic and difficulty.
2. Join it from the second tab with a different name.
3. Start from the host tab and confirm both tabs share the countdown and question order.
4. Answer questions, disconnect/reconnect a tab, and verify the lobby/leaderboard updates.
5. Open Question Bank and test search/filter/delete.

For a quick syntax check, run `node --check js/app.js`. A configured Supabase project is required for the multiplayer and bank flows.

## PDF import workflow

Open **Question bank**, choose **Import PDF**, and select a PDF containing blocks like:

```text
1. Who created the heavens and the earth?
A. God B. Moses C. David D. Solomon
Answer: A
Reference: Genesis 1:1
```

The browser extracts text with PDF.js and parses the numbered blocks. Review and edit the question, answer, and reference, then choose **Confirm and import**. Imported questions receive the `Imported PDF` topic and `Medium` difficulty so they can be found and classified in Supabase afterward. Scanned/image-only PDFs need OCR before this foundation can parse them.

## Deployment on Vercel

Push the folder to GitHub, import the repository in Vercel, and deploy with no build command. The project is static. Supabase remains the database and realtime service. Add no server key to Vercel or the repository.

## Security notes

This is a nickname-based prototype. Public policies allow anyone with the anon key to read and mutate prototype data, and questions include answers in browser responses. For a serious competition, add Supabase Auth, authenticated host ownership, room expiry, server-side answer validation/timestamps in an Edge Function, and policies that prevent players from reading answer fields. Consider a view or RPC that exposes question choices without the answer.

## Structure

```text
index.html
css/style.css
js/app.js
js/config.js
supabase/schema.sql
supabase/sample_questions.sql
```

Created by HASTECH Solutions  
Copyright 2026 HASTECH Solutions

