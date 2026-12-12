-- 37: Konto & Recoupment (12.12.2026) – Artist sieht sein eigenes Konto nur lesend.
-- Betroffen: col 'expenses' mit kp = eigener Artist und entweder verrechenbare Kosten (charge = true)
-- oder Einnahmen / Auszahlungen / Konditionen (kind inc, out, deal). Sonstige Ausgaben und Kaufanfragen bleiben Team-only.
drop policy if exists "konto lesen" on public.docs;
create policy "konto lesen" on public.docs for select to authenticated using (
  public.my_role() = 'artist'
  and col = 'expenses'
  and data->>'kp' = public.my_person()
  and (coalesce((data->>'charge')::boolean, false) or data->>'kind' in ('inc','out','deal'))
);
