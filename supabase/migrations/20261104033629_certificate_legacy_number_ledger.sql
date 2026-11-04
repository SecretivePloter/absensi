-- Imported historical certificate numbers are a numbering ledger, separate from
-- portal-issued PDFs. Duplicate sequence values in the original ledger remain
-- visible for reconciliation instead of being silently discarded.
create table certificate_private.legacy_numbers (
  source_sha256 text not null check (source_sha256 ~ '^[a-f0-9]{64}$'),
  source_row integer not null check (source_row > 0),
  number_text text not null,
  sequence integer not null check (sequence > 0),
  class_label text,
  recipient_name text,
  imported_at timestamptz not null default now(),
  primary key (source_sha256, source_row)
);
create index legacy_numbers_sequence_idx on certificate_private.legacy_numbers (sequence);
alter table certificate_private.legacy_numbers enable row level security;
revoke all on certificate_private.legacy_numbers from public, anon, authenticated;

-- The supplied historical workbook currently ends at 1073. Never lower a
-- counter that may have advanced through an issued portal batch.
update certificate_private.counter
set next_number = greatest(next_number, 1074)
where singleton;
