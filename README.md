# Achilles OS

Daelin's Achilles voice page: a blue orb you talk to.

- Phone: touch and hold anywhere to talk.
- Computer: switch **Listening** on and just talk.

Sign-in is by email link, and only the owner's email gets in. This repo has no secret keys in it: the OpenAI and Claude keys live in Supabase Edge Function secrets, and the page gets a short-lived voice key from the `achilles` edge function (`?voice=token`). Answers about tasks, projects and email come from Claude through `?voice=ask`.
