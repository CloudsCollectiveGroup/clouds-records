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

-- Artist bestätigt, dass eine Auszahlung (kind 'out') bei ihm angekommen ist – ändert nur dieses Feld, nie Beträge.
create or replace function public.konto_bestaetigen(p_id text) returns void
language plpgsql security definer set search_path = public as $$
begin
  update docs set data = data || jsonb_build_object('confirmed', true, 'confirmedAt', now()::text)
  where col = 'expenses' and id = p_id and data->>'kind' = 'out'
    and data->>'kp' = public.my_person() and public.my_role() = 'artist';
  if not found then raise exception 'Nicht erlaubt'; end if;
end $$;
revoke execute on function public.konto_bestaetigen(text) from public, anon;
grant execute on function public.konto_bestaetigen(text) to authenticated;
