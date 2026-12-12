-- 36: Hybrid-Artists als interne Produzenten (12.12.2026) – z. B. 107Amir macht Mix/Master für andere Artists.
-- Er sieht und hakt die Fahrplan-Schritte ab, die ihm zugewiesen sind (tasks.owner = seine Person),
-- und sieht dazu die betroffenen Releases (nur lesen). Alles andere bleibt gesperrt.

create or replace function public.hybrid_task_release(p_rel text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from docs t where t.col = 'tasks' and t.data->>'release' = p_rel and t.data->>'owner' = public.my_person())
$$;
revoke execute on function public.hybrid_task_release(text) from public, anon;
grant execute on function public.hybrid_task_release(text) to authenticated;

drop policy if exists "hybrid auftraege lesen" on public.docs;
create policy "hybrid auftraege lesen" on public.docs for select to authenticated using (
  public.my_role() = 'artist' and public.my_is_hybrid() and (
       (col = 'tasks' and data->>'owner' = public.my_person())
    or (col = 'releases' and public.hybrid_task_release(id))
  )
);

drop policy if exists "hybrid auftraege ändern" on public.docs;
create policy "hybrid auftraege ändern" on public.docs for update to authenticated
  using (public.my_role() = 'artist' and public.my_is_hybrid() and col = 'tasks' and data->>'owner' = public.my_person())
  with check (public.my_role() = 'artist' and public.my_is_hybrid() and col = 'tasks' and data->>'owner' = public.my_person());
