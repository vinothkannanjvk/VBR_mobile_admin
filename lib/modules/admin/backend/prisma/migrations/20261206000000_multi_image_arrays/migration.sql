-- AlterTable
ALTER TABLE "monthly_follow_images"
  ADD COLUMN IF NOT EXISTS "image_urls" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  ADD COLUMN IF NOT EXISTS "document_names" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[];

UPDATE "monthly_follow_images"
SET "image_urls" = ARRAY["image_url"]
WHERE cardinality("image_urls") = 0 AND "image_url" IS NOT NULL AND btrim("image_url") <> '';

UPDATE "monthly_follow_images"
SET "document_names" = ARRAY["document_name"]
WHERE cardinality("document_names") = 0 AND "document_name" IS NOT NULL AND btrim("document_name") <> '';

-- AlterTable
ALTER TABLE "draw_results"
  ADD COLUMN IF NOT EXISTS "proof_urls" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  ADD COLUMN IF NOT EXISTS "document_names" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[];

UPDATE "draw_results"
SET "proof_urls" = ARRAY["proof_url"]
WHERE cardinality("proof_urls") = 0 AND "proof_url" IS NOT NULL AND btrim("proof_url") <> '';

UPDATE "draw_results"
SET "document_names" = ARRAY["document_name"]
WHERE cardinality("document_names") = 0 AND "document_name" IS NOT NULL AND btrim("document_name") <> '';

-- AlterTable
ALTER TABLE "winning_proofs"
  ADD COLUMN IF NOT EXISTS "proof_urls" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
  ADD COLUMN IF NOT EXISTS "document_name" TEXT,
  ADD COLUMN IF NOT EXISTS "document_names" TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[];

UPDATE "winning_proofs"
SET "proof_urls" = ARRAY["proof_url"]
WHERE cardinality("proof_urls") = 0 AND "proof_url" IS NOT NULL AND btrim("proof_url") <> '';
