# Spend Control — one-time setup (about 15 minutes, on your laptop)

You will create two free accounts:
- **Supabase** — the secure cloud database and login
- **GitHub** — hosts the app as a website

After that, your iPhone and laptop open the same website, sign in, and stay in sync.

**Before you start:** unzip the download (right-click the zip file → **Extract All**). You'll use the files in the `spend-control` folder.

---

## 1. Create the database (Supabase)

1. Go to **supabase.com** → **Start your project** → sign up.
2. Click **New project**. Name it `spend-control`, set a database password (keep it somewhere safe), pick the region closest to you, then **Create**. Wait about a minute.
3. Open **SQL Editor** (left menu) → **New query**. Open the file `setup.sql` from this folder, copy all of it, paste it in, and press **Run**. You should see "Success".
4. Go to **Authentication → Sign In / Providers → Email**. Turn **Confirm email** OFF, then save. (It is just you, so email confirmation isn't needed.)
5. Click **Connect** at the top of the dashboard (or **Project Settings → API**). Copy two values:
   - **Project URL** — looks like `https://abcd1234.supabase.co`
   - **Publishable key** (older projects call it the **anon** key) — a long string starting with `sb_publishable_` or `eyJ`

## 2. Put the app online (GitHub Pages)

1. Go to **github.com** → **Sign up**.
2. Click **+** (top right) → **New repository**. Name it `spend-control`, choose **Public**, then **Create repository**.
3. On the new page, click **uploading an existing file**. Drag **everything inside this folder** (all files and the `fonts`, `icons` and `lib` folders) into the page. Then click **Commit changes**.
4. Click `config.js` in the file list → the pencil icon (Edit). Replace the two placeholder values with your Project URL and Publishable key (keep the quotes). Then click **Commit changes**.
5. Go to **Settings → Pages**. Under **Branch**, choose `main` and `/ (root)`, then **Save**.
6. Wait 1–2 minutes and refresh that page. Your app's address appears at the top, like:
   `https://YOUR-USERNAME.github.io/spend-control/`

## 3. Create your account

1. Open your app's address on the laptop. Click **Create your account**, then enter your email and a password (at least 8 characters).
2. Back in Supabase: **Authentication → Sign In / Providers** → turn **Allow new users to sign up** OFF, then save.
   Now nobody else can create an account in your app.

## 4. Install it on your iPhone

1. Open your app's address in **Safari** (it must be Safari).
2. Tap the **Share** button → **Add to Home Screen** → **Add**.
3. Open **Spend Control** from your Home Screen and sign in with the same email and password.

## 5. Install it on your Windows laptop (optional)

In Edge or Chrome, open the address and click the **install** icon at the right end of the address bar (or menu → **Apps → Install this site as an app**).

---

### Good to know
- **Security:** the Project URL and Publishable key are meant to be public. Your data is protected by your password and by the database rules in `setup.sql`, so each account can only ever read its own rows.
- **Offline:** you can add expenses without a connection. They're kept on the phone and upload automatically when you're back online. The status in the top corner shows "Synced", "Saving…" or how many changes are waiting.
- **Free plan:** Supabase pauses free projects after about a week with no activity. If that happens, open supabase.com and click **Restore project**. Your data is kept.
- **Backups:** Preferences → **Full backup (JSON)** downloads everything. **Restore from a backup file** merges it back in.
- **Updating the app later:** upload the new files to the same GitHub repository, but keep your edited `config.js`. The app shows "A new version is ready" the next time you open it.
