# Ultron AI public website

One-page site where people ask for an AI assistant or a website. Requests go
into the Ultron hub (`public.inquiries`) and show on the Dashboard's Hub tab.

- `index.html` is the whole site (no build step). Style: Midnight Aurora, Inter.
- The form calls the hub function `submit_inquiry` (see `../supabase/013_public_inquiry_form.sql`)
  with the public publishable key. That key can only call this one function;
  it cannot read or change any table. The function checks every field,
  ignores bots (hidden field) and limits repeat sends.
- Not published yet. Merging this into `main` would make it live on this
  repo's GitHub Pages at `/website/`. Pick the real domain first.
