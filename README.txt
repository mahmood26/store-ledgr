STORELEDGER V2 - BEGINNER SETUP
================================

WHAT IS INCLUDED
- index.html, style.css, app.js: updated StoreLedger web app
- config.js: your Supabase project URL and public anon/publishable key
- schema.sql: database tables, security policies and setup functions
- manifest.json, sw.js: installable PWA shell

IMPORTANT
This is a cloud-connected starter build. It is NOT live until you create a Supabase project, run schema.sql, configure config.js and deploy all files. Never place a Supabase service_role key in config.js. Use only the public anon/publishable key.

STEP 1 - CREATE SUPABASE PROJECT
1. Open https://supabase.com and create an account.
2. Create a new project. Save the database password somewhere safe.
3. Wait for the project to finish provisioning.
4. Open Project Settings -> API (or Data API / API Keys depending on the dashboard layout).
5. Copy the Project URL and the public anon/publishable key.

STEP 2 - CREATE DATABASE
1. In Supabase, open SQL Editor.
2. Choose New query.
3. Open schema.sql from this ZIP in a text editor.
4. Copy all its contents into SQL Editor.
5. Click Run. Confirm that the query completes successfully.

STEP 3 - CONNECT THE WEBSITE
1. Open config.js in Notepad or VS Code.
2. Replace YOUR_SUPABASE_PROJECT_URL with your Project URL.
3. Replace YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY with the public anon/publishable key.
4. Keep the quotation marks around both values.
5. Save config.js.
6. Do NOT use the service_role / secret key.

STEP 4 - DEPLOY TO GITHUB PAGES
1. Extract this ZIP on your computer.
2. Open your GitHub repository: https://github.com/mahmood26/store-ledgr (confirm exact repository spelling in your GitHub account).
3. Upload/replace these files in the repository root: index.html, style.css, app.js, config.js, manifest.json, sw.js.
4. Upload schema.sql and README.txt too if you want to keep setup documentation in the repo. They are not needed by the website itself.
5. Commit the changes and wait for GitHub Pages to publish.
6. Open the live site and hard-refresh (Ctrl+F5).

STEP 5 - CREATE THE FIRST SHOP
1. Open the deployed site.
2. Choose Create shop account.
3. Enter owner name, shop name, email and password (8+ characters).
4. If Supabase email confirmation is enabled, confirm the email, then sign in.
5. The first sign-in creates the shop and owner membership using the shop name saved in signup metadata.

STEP 6 - ADD STAFF
1. Each staff member creates their own StoreLedger account using their email.
2. The staff member must confirm their email and sign in once.
3. The owner opens Team in the shop dashboard.
4. Enter the staff member's registered email and click Add staff.
5. The staff member signs out and signs in again. They will then see the shop ledger.

SECURITY AND CURRENT LIMITATIONS
- Row Level Security (RLS) is enabled by the supplied SQL. Do not disable it.
- Owners can update branding, add/remove staff and delete shop records. Staff can view customers and create/update customer details and add ledger transactions. Staff cannot change shop branding or manage team membership.
- This starter app supports one active shop per login in the UI. The database membership model allows membership records, but multi-shop switching is not implemented.
- Staff invitations are not email invitations yet. Staff must register first; the owner then attaches the registered email to the shop.
- Subscription billing, automated expiry, admin billing dashboard, PDF statements, inventory, and custom domain branding are not implemented yet.
- Supabase email confirmation and password recovery redirect settings may need your deployed GitHub Pages URL added under Authentication -> URL Configuration.
- Review the RLS SQL with a developer before handling real financial records. Test with two separate accounts and verify one shop cannot access another shop's data.
- Export CSV regularly. Test backup and restore procedures before commercial launch.
