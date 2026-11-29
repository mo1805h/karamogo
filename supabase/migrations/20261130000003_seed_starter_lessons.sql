with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 1, 1, 'Les voyelles A et I', 'Aujourd''hui, on apprend deux lettres : A, comme dans « ananas », et I, comme dans « igname ». Écoute bien, puis touche la bonne lettre.', '🔤') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_letter', 'Touche la lettre A.', null, '["A", "I", "O", "E"]'::jsonb, 'A'),
((select id from l), 2, 'choose_letter', 'Touche la lettre I.', null, '["E", "I", "A", "U"]'::jsonb, 'I'),
((select id from l), 3, 'choose_letter', 'Quelle lettre entends-tu au début de « ananas » ?', null, '["I", "O", "A", "U"]'::jsonb, 'A'),
((select id from l), 4, 'choose_letter', 'Quelle lettre entends-tu au début de « igname » ?', null, '["A", "I", "E", "O"]'::jsonb, 'I'),
((select id from l), 5, 'choose_letter', 'Touche encore la lettre A.', null, '["O", "U", "I", "A"]'::jsonb, 'A');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 1, 2, 'Les voyelles O, U et E', 'On continue avec trois voyelles : O comme « orange », U comme « usine », et E comme « école ».', '🔤') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_letter', 'Touche la lettre O.', null, '["O", "A", "U", "I"]'::jsonb, 'O'),
((select id from l), 2, 'choose_letter', 'Touche la lettre U.', null, '["E", "O", "U", "A"]'::jsonb, 'U'),
((select id from l), 3, 'choose_letter', 'Touche la lettre E.', null, '["I", "E", "A", "O"]'::jsonb, 'E'),
((select id from l), 4, 'choose_letter', 'Quelle lettre entends-tu au début de « orange » ?', null, '["U", "O", "E", "A"]'::jsonb, 'O'),
((select id from l), 5, 'choose_letter', 'Quelle lettre entends-tu au début de « école » ?', null, '["A", "I", "E", "U"]'::jsonb, 'E');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 2, 3, 'Les lettres M et B', 'Voici deux consonnes : M, comme « maman », et B, comme « bébé ». Écoute le son de chaque lettre.', '🔤') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_letter', 'Touche la lettre M.', null, '["M", "B", "N", "P"]'::jsonb, 'M'),
((select id from l), 2, 'choose_letter', 'Touche la lettre B.', null, '["D", "B", "M", "P"]'::jsonb, 'B'),
((select id from l), 3, 'choose_letter', 'Quelle lettre entends-tu au début de « maman » ?', null, '["B", "N", "M", "A"]'::jsonb, 'M'),
((select id from l), 4, 'choose_letter', 'Quelle lettre entends-tu au début de « bébé » ?', null, '["M", "B", "D", "E"]'::jsonb, 'B'),
((select id from l), 5, 'choose_letter', 'Quelle lettre entends-tu au début de « marché » ?', null, '["M", "B", "A", "P"]'::jsonb, 'M');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 2, 4, 'Les syllabes MA, MI, MO', 'Quand on met M et A ensemble, on lit MA. M et I font MI. M et O font MO.', '🗣️') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_syllable', 'Touche la syllabe MA.', null, '["MA", "MI", "MO", "BA"]'::jsonb, 'MA'),
((select id from l), 2, 'choose_syllable', 'Touche la syllabe MI.', null, '["MO", "MA", "MI", "BI"]'::jsonb, 'MI'),
((select id from l), 3, 'choose_syllable', 'Touche la syllabe MO.', null, '["MI", "BO", "MA", "MO"]'::jsonb, 'MO'),
((select id from l), 4, 'choose_syllable', 'M et A, ça fait…', null, '["AM", "MA", "MI", "BA"]'::jsonb, 'MA'),
((select id from l), 5, 'choose_syllable', 'Quelle syllabe entends-tu au début de « moto » ?', null, '["MA", "MO", "MI", "BO"]'::jsonb, 'MO');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 3, 5, 'Les syllabes BA, BI, BO', 'B et A font BA. B et I font BI. B et O font BO.', '🗣️') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_syllable', 'Touche la syllabe BA.', null, '["BA", "MA", "BO", "BI"]'::jsonb, 'BA'),
((select id from l), 2, 'choose_syllable', 'Touche la syllabe BI.', null, '["BO", "BI", "MI", "BA"]'::jsonb, 'BI'),
((select id from l), 3, 'choose_syllable', 'Touche la syllabe BO.', null, '["BA", "MO", "BO", "BI"]'::jsonb, 'BO'),
((select id from l), 4, 'choose_syllable', 'Quelle syllabe entends-tu au début de « banane » ?', null, '["BA", "BI", "MA", "BO"]'::jsonb, 'BA'),
((select id from l), 5, 'choose_syllable', 'Quelle syllabe entends-tu au début de « bol » ?', null, '["BI", "BA", "BO", "MO"]'::jsonb, 'BO');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('lecture', 3, 6, 'Mes premiers mots', 'Avec les syllabes, on peut lire des mots ! MA et MA font MAMA. A et MI font AMI.', '📖') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_word', 'Touche le mot « mama ».', null, '["mama", "papa", "bébé", "ami"]'::jsonb, 'mama'),
((select id from l), 2, 'choose_word', 'Touche le mot « ami ».', null, '["ami", "mami", "moto", "amie"]'::jsonb, 'ami'),
((select id from l), 3, 'choose_word', 'Touche le mot « moto ».', null, '["mimi", "moto", "mama", "bobo"]'::jsonb, 'moto'),
((select id from l), 4, 'choose_word', 'Touche le mot « bébé ».', null, '["bobo", "papa", "bébé", "beau"]'::jsonb, 'bébé'),
((select id from l), 5, 'choose_word', 'Touche le mot « papa ».', null, '["papa", "mama", "pipi", "bébé"]'::jsonb, 'papa');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('calcul', 1, 1, 'Compter jusqu''à 5', 'On va compter ensemble : un, deux, trois, quatre, cinq. Compte les objets, puis touche le bon nombre.', '🥭') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'count_objects', 'Combien de mangues vois-tu ?', '🥭🥭', '["1", "2", "3", "4"]'::jsonb, '2'),
((select id from l), 2, 'count_objects', 'Combien de mangues vois-tu ?', '🥭🥭🥭', '["2", "3", "4", "5"]'::jsonb, '3'),
((select id from l), 3, 'count_objects', 'Combien de poules vois-tu ?', '🐔🐔🐔🐔🐔', '["3", "4", "5", "2"]'::jsonb, '5'),
((select id from l), 4, 'count_objects', 'Combien de ballons vois-tu ?', '⚽⚽⚽⚽', '["1", "4", "3", "5"]'::jsonb, '4'),
((select id from l), 5, 'count_objects', 'Combien d''étoiles vois-tu ?', '⭐', '["1", "2", "3", "4"]'::jsonb, '1');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('calcul', 1, 2, 'Compter jusqu''à 10', 'Maintenant, on compte jusqu''à dix : six, sept, huit, neuf, dix.', '🔢') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'count_objects', 'Combien de mangues vois-tu ?', '🥭🥭🥭🥭🥭🥭', '["5", "6", "7", "8"]'::jsonb, '6'),
((select id from l), 2, 'count_objects', 'Combien de poules vois-tu ?', '🐔🐔🐔🐔🐔🐔🐔🐔', '["6", "7", "8", "9"]'::jsonb, '8'),
((select id from l), 3, 'count_objects', 'Combien d''étoiles vois-tu ?', '⭐⭐⭐⭐⭐⭐⭐⭐⭐⭐', '["7", "8", "9", "10"]'::jsonb, '10'),
((select id from l), 4, 'count_objects', 'Combien de ballons vois-tu ?', '⚽⚽⚽⚽⚽⚽⚽', '["5", "7", "9", "6"]'::jsonb, '7'),
((select id from l), 5, 'count_objects', 'Combien de mangues vois-tu ?', '🥭🥭🥭🥭🥭🥭🥭🥭🥭', '["8", "9", "10", "7"]'::jsonb, '9');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('calcul', 2, 3, 'Reconnaître les nombres', 'Chaque nombre a un nom et un chiffre. Écoute le nom, puis touche le bon chiffre.', '🔢') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_number', 'Touche le nombre sept.', null, '["1", "7", "4", "9"]'::jsonb, '7'),
((select id from l), 2, 'choose_number', 'Touche le nombre trois.', null, '["8", "5", "3", "2"]'::jsonb, '3'),
((select id from l), 3, 'choose_number', 'Touche le nombre neuf.', null, '["6", "9", "0", "4"]'::jsonb, '9'),
((select id from l), 4, 'choose_number', 'Touche le nombre cinq.', null, '["5", "2", "8", "3"]'::jsonb, '5'),
((select id from l), 5, 'choose_number', 'Touche le nombre dix.', null, '["1", "10", "0", "6"]'::jsonb, '10');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('calcul', 2, 4, 'Additions jusqu''à 10', 'Additionner, c''est mettre ensemble. Deux mangues plus une mangue, ça fait trois mangues.', '➕') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_number', 'Combien font 2 + 1 ?', '2 + 1 = ?', '["2", "3", "4", "1"]'::jsonb, '3'),
((select id from l), 2, 'choose_number', 'Combien font 3 + 2 ?', '3 + 2 = ?', '["4", "6", "5", "3"]'::jsonb, '5'),
((select id from l), 3, 'choose_number', 'Combien font 4 + 4 ?', '4 + 4 = ?', '["8", "6", "7", "9"]'::jsonb, '8'),
((select id from l), 4, 'choose_number', 'Combien font 5 + 2 ?', '5 + 2 = ?', '["6", "8", "7", "3"]'::jsonb, '7'),
((select id from l), 5, 'choose_number', 'Combien font 6 + 4 ?', '6 + 4 = ?', '["9", "10", "8", "11"]'::jsonb, '10');

with l as (insert into public.lessons (subject, level, sort_order, title_fr, intro_fr, emoji) values ('calcul', 3, 5, 'Soustractions jusqu''à 10', 'Soustraire, c''est enlever. Si tu as cinq mangues et que tu en manges deux, il en reste trois.', '➖') returning id)
insert into public.exercises (lesson_id, sort_order, kind, prompt_fr, display, options, answer) values
((select id from l), 1, 'choose_number', 'Combien font 3 - 1 ?', '3 - 1 = ?', '["1", "2", "3", "4"]'::jsonb, '2'),
((select id from l), 2, 'choose_number', 'Combien font 5 - 2 ?', '5 - 2 = ?', '["2", "3", "4", "7"]'::jsonb, '3'),
((select id from l), 3, 'choose_number', 'Combien font 7 - 3 ?', '7 - 3 = ?', '["3", "5", "4", "10"]'::jsonb, '4'),
((select id from l), 4, 'choose_number', 'Combien font 9 - 4 ?', '9 - 4 = ?', '["5", "6", "4", "3"]'::jsonb, '5'),
((select id from l), 5, 'choose_number', 'Combien font 10 - 5 ?', '10 - 5 = ?', '["4", "6", "5", "15"]'::jsonb, '5');
