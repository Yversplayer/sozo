-- Prépare une base VIERGE à recevoir une copie de Sōzō : le rôle du serveur,
-- sans BYPASSRLS (les règles de la base s'appliquent donc à lui), et le droit
-- d'y créer ses tables.
--
-- Joué chaque nuit par l'essai de restauration. Le jour d'une vraie panne : à
-- coller dans Supabase (SQL Editor) d'un projet NEUF (docs/SAUVEGARDE.md).
CREATE ROLE sozo_app NOLOGIN NOBYPASSRLS;
GRANT sozo_app TO postgres;
GRANT USAGE, CREATE ON SCHEMA public TO sozo_app;
