-- 38: Lyrics pro Song (12.12.2026) – col 'lyrics', id = Release-ID, data.release = Release-ID.
-- Team und Produzent sind über die bestehenden Regeln abgedeckt. Zusätzlich: der Artist des Releases
-- darf die Lyrics seines eigenen Songs lesen, anlegen und ändern (z. B. Neira bei „Als Kind zu leise“).
create or replace function public.lyrics_mine(p_release text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from docs where col = 'releases' and id = p_release and data->>'artist' = public.my_person())
$$;
revoke execute on function public.lyrics_mine(text) from public, anon;
grant execute on function public.lyrics_mine(text) to authenticated;

drop policy if exists "lyrics lesen" on public.docs;
create policy "lyrics lesen" on public.docs for select to authenticated using (
  public.my_role() = 'artist' and col = 'lyrics' and public.lyrics_mine(data->>'release'));

drop policy if exists "lyrics anlegen" on public.docs;
create policy "lyrics anlegen" on public.docs for insert to authenticated with check (
  public.my_role() = 'artist' and col = 'lyrics' and id = data->>'release' and public.lyrics_mine(data->>'release'));

drop policy if exists "lyrics ändern" on public.docs;
create policy "lyrics ändern" on public.docs for update to authenticated
  using (public.my_role() = 'artist' and col = 'lyrics' and public.lyrics_mine(data->>'release'))
  with check (public.my_role() = 'artist' and col = 'lyrics' and id = data->>'release' and public.lyrics_mine(data->>'release'));
