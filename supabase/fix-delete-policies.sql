-- Mengizinkan akun admin menghapus proyek, skill, sertifikasi, dan pesan.
--
-- Cara pakai: tempel seluruh isi file ini di Supabase Dashboard > SQL Editor
-- lalu klik Run. Aman dijalankan lebih dari sekali dan tidak menghapus data.
--
-- Jika ada lebih dari satu akun di Authentication > Users, isi admin_email di bawah
-- dengan email yang dipakai login ke halaman admin.

begin;

do $$
declare
  admin_email text := '';  -- kosongkan jika hanya ada satu akun
  admin_id uuid;
  total int;
  t text;
begin
  select count(*) into total
  from auth.users where admin_email = '' or lower(email) = lower(admin_email);

  if total <> 1 then
    raise exception 'Ditemukan % akun yang cocok. Isi admin_email dengan email admin yang benar.', total;
  end if;

  select id into admin_id
  from auth.users where admin_email = '' or lower(email) = lower(admin_email);

  foreach t in array array['projects', 'skills', 'certifications', 'messages'] loop
    execute format('grant delete on public.%I to authenticated', t);
    execute format('drop policy if exists "Admin can delete" on public.%I', t);
    execute format(
      'create policy "Admin can delete" on public.%I for delete to authenticated using (auth.uid() = %L::uuid)',
      t, admin_id);
  end loop;
end $$;

commit;

-- Periksa hasilnya: daftar semua policy pada keempat tabel.
select tablename, policyname, cmd, roles, qual
from pg_policies
where schemaname = 'public'
  and tablename in ('projects', 'skills', 'certifications', 'messages')
order by tablename, cmd;
