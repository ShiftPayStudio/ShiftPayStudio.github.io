-- ShiftPay profile avatar storage setup
-- Run once in Supabase Dashboard > SQL Editor.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('profile-photos', 'profile-photos', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "ShiftPay users upload own avatar" on storage.objects;
create policy "ShiftPay users upload own avatar"
on storage.objects for insert to authenticated
with check (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "ShiftPay users update own avatar" on storage.objects;
create policy "ShiftPay users update own avatar"
on storage.objects for update to authenticated
using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "ShiftPay users delete own avatar" on storage.objects;
create policy "ShiftPay users delete own avatar"
on storage.objects for delete to authenticated
using (bucket_id = 'profile-photos' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "ShiftPay public avatar read" on storage.objects;
create policy "ShiftPay public avatar read"
on storage.objects for select to public
using (bucket_id = 'profile-photos');
