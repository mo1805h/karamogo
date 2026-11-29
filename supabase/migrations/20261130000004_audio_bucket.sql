-- Public bucket for recorded lesson audio (Mooré, Dioula, French). Uploads are done from the dashboard.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('audio', 'audio', true, 5242880, array['audio/mpeg','audio/mp4','audio/aac','audio/ogg','audio/wav','audio/x-m4a'])
on conflict (id) do nothing;
