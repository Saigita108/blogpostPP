# soft orbit

A quiet Astro journal and daily planner. Journal entries are published with tags, and the planner keeps a shared, date-by-date record of intentions and checked-off tasks.

## Run locally

Requires Node.js 22.23.4 or newer.

```sh
npm install
cp .env.example .env
npm run dev
```

Run `npm run check` for Astro/TypeScript diagnostics and `npm run build` for a production build.

## Deploy to GitHub Pages

The workflow in [`.github/workflows/deploy.yml`](./.github/workflows/deploy.yml) builds this Astro site and publishes its `dist` output. In the repository's **Settings → Pages**, set the build and deployment source to **GitHub Actions**. The site uses the `/blogpostPP/` project-site base path.

## Set up shared Supabase storage

1. Create a Supabase project and open its SQL Editor.
2. Run [`supabase/schema.sql`](./supabase/schema.sql).
3. In Supabase Authentication, create the owner account. Copy that account's user ID.
4. In the SQL Editor, grant that account editing access:

   ```sql
   insert into public.site_admins (user_id)
   values ('YOUR_AUTH_USER_ID');
   ```

5. Copy the project URL and anon/public key from Supabase project settings into `.env`, along with the same user ID:

   ```dotenv
   PUBLIC_SUPABASE_URL=https://your-project.supabase.co
   PUBLIC_SUPABASE_ANON_KEY=your-public-anon-key
   PUBLIC_EDITOR_USER_ID=your-auth-user-uuid
   ```

6. Restart the dev server. Sign in from the Journal or Planning page to publish notes and update the shared planner.

The Supabase anon key is intended to be public; never put a service-role key in the site. Row-level security lets anyone read published notes and daily plans, but only the account added to `site_admins` can change them. If Supabase is not configured, the site clearly reports that shared data is unavailable rather than pretending local changes are public.

## Pages

- `/` — home
- `/journal` — tagged posts and the owner's publishing form
- `/planning` — public daily history and the owner's editable plan and checklist
- `/one-dance` — a deliberately blank concept page with only its title
