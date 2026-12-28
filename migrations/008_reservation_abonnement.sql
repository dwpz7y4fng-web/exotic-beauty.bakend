-- Migration 008 — Réservation « abonnée » sans paiement (abonnement Regard libre)
--
-- Permet de poser un rendez-vous d'abonnement SANS acompte, en gardant une trace
-- de la formule choisie et de l'abonnement Stripe d'où vient la réservation.
--   • subscription_plan        : 'cil_a_cil' | 'mixte' | 'volume_russe' (null = résa normale)
--   • stripe_subscription_id   : l'abonnement Stripe (sub_...) — sert à limiter à
--                                1 rendez-vous par mois et à retrouver l'abonnée.
--
-- À exécuter UNE fois à la main dans la console SQL de Railway.
-- Sans risque, réversible (les colonnes sont simplement ajoutées, vides).

ALTER TABLE bookings ADD COLUMN IF NOT EXISTS subscription_plan      text;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS stripe_subscription_id text;

-- Pour retrouver vite les rendez-vous d'un même abonnement (contrôle « 1 par mois »).
CREATE INDEX IF NOT EXISTS bookings_subscription_idx
  ON bookings (stripe_subscription_id)
  WHERE stripe_subscription_id IS NOT NULL;

-- Vérification (doit renvoyer les 2 colonnes) :
-- SELECT column_name FROM information_schema.columns
--   WHERE table_name = 'bookings' AND column_name IN ('subscription_plan', 'stripe_subscription_id');
