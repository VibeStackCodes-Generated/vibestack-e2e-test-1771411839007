CREATE TYPE difficulty_level AS ENUM ('easy', 'medium', 'hard');

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "recipes" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "title" TEXT NOT NULL,
  "slug" TEXT NOT NULL,
  "summary" TEXT,
  "description" TEXT,
  "cover_image_url" TEXT,
  "prep_time_minutes" INTEGER,
  "cook_time_minutes" INTEGER,
  "total_time_minutes" INTEGER,
  "servings" INTEGER,
  "difficulty" TEXT,
  "cuisine" TEXT,
  "tags" TEXT NOT NULL DEFAULT '{}'::text[],
  "published" BOOLEAN NOT NULL DEFAULT true,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipes_updated_at BEFORE UPDATE ON "recipes" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_ingredients" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "recipe_id" UUID NOT NULL,
  "position" INTEGER NOT NULL DEFAULT 0,
  "ingredient" TEXT NOT NULL,
  "quantity" NUMERIC,
  "unit" TEXT,
  "note" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipe_ingredients_updated_at BEFORE UPDATE ON "recipe_ingredients" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_steps" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "recipe_id" UUID NOT NULL,
  "step_number" INTEGER NOT NULL,
  "instruction" TEXT NOT NULL,
  "image_url" TEXT,
  "timer_seconds" INTEGER,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipe_steps_updated_at BEFORE UPDATE ON "recipe_steps" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "recipe_images" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "recipe_id" UUID NOT NULL,
  "position" INTEGER NOT NULL DEFAULT 0,
  "image_url" TEXT NOT NULL,
  "alt_text" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_recipe_images_updated_at BEFORE UPDATE ON "recipe_images" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for recipes

CREATE OR REPLACE FUNCTION get_recipes_stats()
RETURNS TABLE(total_count bigint, avg_total_time_minutes numeric, sum_total_time_minutes numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(total_time_minutes)::numeric,
    sum(total_time_minutes)::numeric
  FROM public.recipes;
$$;