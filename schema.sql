-- StoreLedger V2 schema. Run the entire script in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.shops (
  id uuid primary key default gen_random_uuid(),
  shop_name text not null,
  logo_url text,
  brand_color text not null default '#0f766e',
  currency_symbol text not null default 'Rs.',
  default_country_code text not null default '92',
  reminder_language text not null default 'en' check (reminder_language in ('en','ur')),
  created_at timestamptz not null default now()
);

create table if not exists public.shop_members (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('owner','staff')),
  created_at timestamptz not null default now(),
  unique(shop_id,user_id)
);

create table if not exists public.customers (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  name text not null,
  phone text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create index if not exists customers_shop_name_idx on public.customers(shop_id, lower(name));

create table if not exists public.ledger_transactions (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  customer_id uuid not null references public.customers(id) on delete cascade,
  entry_type text not null check (entry_type in ('udhar','payment')),
  transaction_date date not null default current_date,
  amount numeric(14,2) not null check (amount > 0),
  notes text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
create index if not exists ledger_transactions_shop_date_idx on public.ledger_transactions(shop_id, transaction_date desc);
create index if not exists ledger_transactions_customer_idx on public.ledger_transactions(customer_id);

create or replace function public.is_shop_member(p_shop_id uuid)
returns boolean language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.shop_members where shop_id=p_shop_id and user_id=auth.uid());
$$;
create or replace function public.is_shop_owner(p_shop_id uuid)
returns boolean language sql stable security definer set search_path=public as $$
  select exists(select 1 from public.shop_members where shop_id=p_shop_id and user_id=auth.uid() and role='owner');
$$;

create or replace function public.bootstrap_shop(p_shop_name text, p_owner_name text default '')
returns uuid language plpgsql security definer set search_path=public,auth as $$
declare new_shop_id uuid;
begin
  if auth.uid() is null then raise exception 'You must be signed in.'; end if;
  if exists(select 1 from public.shop_members where user_id=auth.uid()) then
    select shop_id into new_shop_id from public.shop_members where user_id=auth.uid() order by created_at limit 1;
    return new_shop_id;
  end if;
  insert into public.shops(shop_name) values (coalesce(nullif(trim(p_shop_name),''),'My Store')) returning id into new_shop_id;
  insert into public.shop_members(shop_id,user_id,role) values(new_shop_id,auth.uid(),'owner');
  return new_shop_id;
end; $$;

-- Staff must register their own account first. The owner then adds the registered email here.
create or replace function public.add_staff_by_email(p_email text)
returns uuid language plpgsql security definer set search_path=public,auth as $$
declare target_user uuid; owner_shop uuid; new_member uuid;
begin
  select shop_id into owner_shop from public.shop_members where user_id=auth.uid() and role='owner' order by created_at limit 1;
  if owner_shop is null then raise exception 'Only a shop owner can add staff.'; end if;
  select id into target_user from auth.users where lower(email)=lower(trim(p_email));
  if target_user is null then raise exception 'No registered account found for this email. Ask the staff member to create a StoreLedger account first.'; end if;
  if target_user=auth.uid() then raise exception 'You are already the shop owner.'; end if;
  insert into public.shop_members(shop_id,user_id,role) values(owner_shop,target_user,'staff')
  on conflict(shop_id,user_id) do update set role='staff' returning id into new_member;
  return new_member;
end; $$;

grant execute on function public.is_shop_member(uuid) to authenticated;
grant execute on function public.is_shop_owner(uuid) to authenticated;
grant execute on function public.bootstrap_shop(text,text) to authenticated;
grant execute on function public.add_staff_by_email(text) to authenticated;

alter table public.shops enable row level security;
alter table public.shop_members enable row level security;
alter table public.customers enable row level security;
alter table public.ledger_transactions enable row level security;

drop policy if exists "Members can view their shops" on public.shops;
create policy "Members can view their shops" on public.shops for select to authenticated using(public.is_shop_member(id));
drop policy if exists "Owners update shop branding" on public.shops;
create policy "Owners update shop branding" on public.shops for update to authenticated using(public.is_shop_owner(id)) with check(public.is_shop_owner(id));

drop policy if exists "Members view shop membership" on public.shop_members;
create policy "Members view shop membership" on public.shop_members for select to authenticated using(public.is_shop_member(shop_id));
drop policy if exists "Owners remove staff" on public.shop_members;
create policy "Owners remove staff" on public.shop_members for delete to authenticated using(public.is_shop_owner(shop_id) and role='staff');

drop policy if exists "Members read customers" on public.customers;
create policy "Members read customers" on public.customers for select to authenticated using(public.is_shop_member(shop_id));
drop policy if exists "Members add customers" on public.customers;
create policy "Members add customers" on public.customers for insert to authenticated with check(public.is_shop_member(shop_id) and created_by=auth.uid());
drop policy if exists "Members update customers" on public.customers;
create policy "Members update customers" on public.customers for update to authenticated using(public.is_shop_member(shop_id)) with check(public.is_shop_member(shop_id));
drop policy if exists "Owners delete customers" on public.customers;
create policy "Owners delete customers" on public.customers for delete to authenticated using(public.is_shop_owner(shop_id));

drop policy if exists "Members read transactions" on public.ledger_transactions;
create policy "Members read transactions" on public.ledger_transactions for select to authenticated using(public.is_shop_member(shop_id));
drop policy if exists "Members add transactions" on public.ledger_transactions;
create policy "Members add transactions" on public.ledger_transactions for insert to authenticated with check(public.is_shop_member(shop_id) and created_by=auth.uid() and exists(select 1 from public.customers c where c.id=ledger_transactions.customer_id and c.shop_id=ledger_transactions.shop_id));
drop policy if exists "Owners delete transactions" on public.ledger_transactions;
create policy "Owners delete transactions" on public.ledger_transactions for delete to authenticated using(public.is_shop_owner(shop_id));
