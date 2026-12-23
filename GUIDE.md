# Connect Supabase and deploy to Vercel

## A. Supabase (database and login)
1. Sign in at supabase.com, choose **New project**, set a name and a strong database password, and pick a region in India (Mumbai) if listed.
2. Open **SQL Editor**, paste all of `schema.sql`, and click **Run**. If you already ran the old schema, run only `grants.sql`.
3. **Authentication > Users > Add user**: email `itechradio@itechbroadcast.local`, your temporary password, tick auto-confirm.
4. In the Authentication sign-in settings, turn **off** "Allow new users to sign up".
5. In the SQL Editor run:
```sql
insert into admins(uid,initial_hash) select id,encrypted_password from auth.users where email='itechradio@itechbroadcast.local';
```
6. Copy the **Project URL** and the **Publishable key** (Project Settings > API Keys) into `config.js`:
```js
window.CFG={url:"https://xxxx.supabase.co",key:"sb_publishable_xxxx"};
```
Never put a secret or service_role key in this file.

## B. Test locally
Open the folder in VS Code and use Live Server. Log in as `itechradio`, set the new password, save a theme, play once, and send a suggestion.

## C. GitHub
Create an empty repository named `itech-broadcast`, then in the VS Code terminal:
```bash
git init
git add .
git commit -m "iTech Broadcast portal"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/itech-broadcast.git
git push -u origin main
```

## D. Vercel
1. Sign in at vercel.com with GitHub.
2. **Add New > Project**, then import `itech-broadcast`.
3. Framework preset **Other**. Leave the build command empty and the root directory as is.
4. Click **Deploy** and open the link on your phone and laptop.

Later changes: `git add .`, `git commit -m "update"`, `git push`. Vercel redeploys by itself.

## Problems
- "permission denied" or code 42501: run `grants.sql`.
- "Not an administrator": repeat step A5.
- "Wrong username or password": check the user's email in step A3; type only `itechradio` on the site.
- Old design still showing: hard refresh with Ctrl+Shift+R.
