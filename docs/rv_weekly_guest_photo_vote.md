# RV weekly guest-photo competition

The guest gallery includes a live weekly poll. The competition uses the Asia/Tehran calendar: Saturday 00:00 through Friday 24:00. Each SMS-verified Royal Club member has one irrevocable vote per week; each member may have one approved candidate. One winner gets 5,000 RC tickets; ties go to the earliest entered candidate (then UUID); zero valid votes means no award. Scheduled settlement runs every five minutes and uses the existing RC wallet/ledger, not locally earned preview tickets.

## Publishing an entry (management only)
1. Obtain express permission to publish the guest photo, including its chosen public display label; confirm the guest's registered Royal Club membership.
2. Upload the approved image via Supabase Storage to the existing public `royal-one-media` bucket at `rv-weekly/<unique-name>.jpg` (jpeg/png/webp also accepted). Do not upload unpublished or nonconsenting guest photos to this public bucket.
3. In the SQL editor, using an authorized management account, insert a row in `rc.rv_weekly_photos`. Use the real membership UUID, a non-sensitive display label, the exact approved object path and consent time; choose current or upcoming Saturday. For example (replace all placeholders):
```sql
insert into rc.rv_weekly_photos
  (week_start,owner_user_id,display_label,object_path,consent_confirmed_at,published)
values
  (rc.rv_week_start(now()), '<member-uuid>', '<approved display label>',
   'rv-weekly/<file>.jpg', '<actual-consent-timestamp>', true);
```
4. Refresh the poll in the app. It lists only published candidates with existing storage objects. Revoke publication and remove the public Storage object if consent is withdrawn (no direct SQL deletion of Storage objects). Do not edit historical results or ledger rows.

The previous winner is shown for one week while the photo remains published. The panel separately displays the verified online wallet and total photo prizes for the signed-in member. The local prototype game balance is deliberately not merged with online tickets. No fake candidate, vote, winner, or award is seeded.

Production migration: `20261223231242_rv_weekly_guest_photo_vote.sql`. Submit testing from a confirmed RC account; never use real members' account IDs as fixtures. Cron schedules settlement; internal settlement and tables are inaccessible to client roles.
