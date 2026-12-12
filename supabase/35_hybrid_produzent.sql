-- 35: Hybrid-Artists (12.12.2026) – Artist mit eigenem Produzenten-Bereich (z. B. 107Amir).
-- Flag: people.data.producer = true. Zusätzliche Regeln (werden mit den bestehenden per ODER verknüpft):
-- ein Hybrid-Artist darf seine EIGENEN Beats, Monatsplan-Punkte und Produzenten-Content lesen, anlegen und ändern.
-- Andere Artists, fremde Beats und Budgets bleiben unberührt.

create or replace function public.my_is_hybrid() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from docs
    where col = 'people' and id = public.my_person()
      and coalesce((data->>'producer')::boolean, false)
  ) $$;
revoke execute on function public.my_is_hybrid() from public, anon;
grant execute on function public.my_is_hybrid() to authenticated;

drop policy if exists "hybrid lesen" on public.docs;
create policy "hybrid lesen" on public.docs for select to authenticated using (
  public.my_role() = 'artist' and public.my_is_hybrid()
  and col in ('beats','pplan','pcontent') and data->>'producer' = public.my_person()
);

drop policy if exists "hybrid anlegen" on public.docs;
create policy "hybrid anlegen" on public.docs for insert to authenticated with check (
  public.my_role() = 'artist' and public.my_is_hybrid()
  and col in ('beats','pplan','pcontent') and data->>'producer' = public.my_person()
);

drop policy if exists "hybrid ändern" on public.docs;
create policy "hybrid ändern" on public.docs for update to authenticated
  using (public.my_role() = 'artist' and public.my_is_hybrid() and col in ('beats','pplan','pcontent') and data->>'producer' = public.my_person())
  with check (public.my_role() = 'artist' and public.my_is_hybrid() and col in ('beats','pplan','pcontent') and data->>'producer' = public.my_person());
