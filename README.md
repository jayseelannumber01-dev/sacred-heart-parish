# Sacred Heart Church, Madhagondapalli — Parish Family System

This is a bilingual (English/Tamil) starter web application for parish volunteers and administrators.

## Included
- Mobile-friendly parish portal
- Email/password sign-in
- Family registration with multiple members
- Family list, search and CSV export
- Dashboard counts
- Supabase database schema with row-level security policies
- Roles: admin, volunteer, viewer

## Important status
This is a deployable starter project, **not yet a live parish website**. It has no database credentials and no user accounts. Do not enter real parishioner data until the Supabase project is configured, access policies are tested, backups are enabled, and the parish has approved the privacy notice and collection process.

## 1. Create the database
1. Create a Supabase project at https://supabase.com/.
2. Open the project's SQL Editor.
3. Run the complete contents of `schema.sql`.
4. In Authentication settings, disable public sign-ups. The parish administrator should create volunteer accounts.
5. Create the first admin user in Authentication > Users.
6. Copy that user's UUID and run the admin profile insert shown at the bottom of `schema.sql`, replacing `AUTH_USER_UUID_HERE`.
7. Create volunteer users in Authentication > Users, then add each UUID to `profiles` with role `volunteer`. Use `viewer` for read-only accounts.

## 2. Connect the website
1. In Supabase Project Settings > API, copy the Project URL and anon/public key.
2. Open `config.js`.
3. Replace the two placeholder strings with those values.
4. Never use the `service_role` key in browser code.

## 3. Test before launch
- Sign in as admin and volunteer separately.
- Confirm unauthenticated visitors cannot read any family records.
- Confirm viewers cannot insert or update records.
- Confirm volunteers cannot delete records.
- Test on a phone and export a CSV.
- Enable database backups and restrict access to the Supabase project.
- Have the parish review consent wording, data retention, correction requests, and who is authorised to access sacramental records.

## 4. Host the website
You can deploy `index.html` and `config.js` to GitHub Pages, Netlify, or another static host. Keep `schema.sql` private to the administrators/developers; it is not needed by website visitors.

## Current prototype limitations
The initial interface supports family creation, member creation, dashboard totals, family search and CSV export. Editing individual records, detailed sacramental-entry screens, Anbiyam administration, audit history, volunteer assignment scopes, and printable family profiles are planned next modules. The database schema already includes sacramental and Anbiyam tables, but those screens are not yet implemented.

## Privacy note
Collect only information necessary for parish administration. Explain the purpose to families, obtain appropriate consent, limit access by role, do not publish the register, and establish a secure retention/deletion policy. Avoid collecting sensitive notes unless genuinely necessary and specifically authorised.
