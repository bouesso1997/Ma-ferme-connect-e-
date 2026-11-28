-- Diagnostic en lecture seule : accès au module Tâches
-- À exécuter dans Supabase > SQL Editor.
-- Ce script ne modifie aucune donnée ni aucun droit.

-- 1) RLS activé sur les tables concernées
SELECT
  n.nspname AS schema_name,
  c.relname AS table_name,
  c.relrowsecurity AS rls_enabled,
  c.relforcerowsecurity AS rls_forced
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relname IN ('farm_tasks', 'farm_members')
ORDER BY c.relname;

-- 2) Privilèges SQL directs des rôles anon et authenticated
SELECT
  grantee,
  table_name,
  privilege_type
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND table_name IN ('farm_tasks', 'farm_members')
  AND grantee IN ('anon', 'authenticated')
ORDER BY table_name, grantee, privilege_type;

-- 3) Politiques RLS des deux tables
SELECT
  tablename,
  policyname,
  cmd,
  roles,
  qual AS using_expression,
  with_check
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('farm_tasks', 'farm_members')
ORDER BY tablename, policyname;

-- 4) Contraintes de statut des tâches
SELECT
  conname,
  pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'public.farm_tasks'::regclass
  AND contype = 'c';
