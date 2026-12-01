-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('USER', 'SUPER_ADMIN', 'CONTENT_ADMIN', 'NOTIFICATION_ADMIN', 'VIEWER');

-- CreateEnum
CREATE TYPE "CountryCode" AS ENUM ('malaysia', 'singapore', 'india');

-- CreateEnum
CREATE TYPE "PublishStatus" AS ENUM ('Draft', 'Published');

-- CreateEnum
CREATE TYPE "NotificationStatus" AS ENUM ('Sent', 'Scheduled');

-- CreateEnum
CREATE TYPE "ContentType" AS ENUM ('welcome', 'about_us', 'terms', 'privacy');

-- CreateTable
CREATE TABLE "users" (
    "id" TEXT NOT NULL,
    "display_id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role" "UserRole" NOT NULL DEFAULT 'USER',
    "is_vip" BOOLEAN NOT NULL DEFAULT false,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "selected_country" "CountryCode",
    "selected_segment" TEXT,
    "notifications_enabled" BOOLEAN NOT NULL DEFAULT true,
    "language" TEXT NOT NULL DEFAULT 'English',
    "last_login_at" TIMESTAMP(3),
    "reset_token_hash" TEXT,
    "reset_token_expires_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "refresh_tokens" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMP(3) NOT NULL,
    "revoked_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "refresh_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_login_logs" (
    "id" TEXT NOT NULL,
    "user_id" TEXT NOT NULL,
    "ip_address" TEXT,
    "user_agent" TEXT,
    "logged_in_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_login_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "predictions" (
    "id" TEXT NOT NULL,
    "segment" TEXT NOT NULL,
    "country" "CountryCode" NOT NULL,
    "country_name" TEXT NOT NULL,
    "date" TEXT NOT NULL,
    "base_numbers" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "numbers_3d" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "extra_3d" TEXT,
    "today_focus" TEXT NOT NULL,
    "focus_label" TEXT,
    "abc_numbers" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "numbers_4d" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "status" "PublishStatus" NOT NULL DEFAULT 'Published',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "predictions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "vip_numbers" (
    "id" TEXT NOT NULL,
    "country" TEXT NOT NULL,
    "country_type" "CountryCode" NOT NULL,
    "provider" TEXT NOT NULL,
    "segment" TEXT NOT NULL,
    "date" TEXT NOT NULL,
    "numbers" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "numbers_3d" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "status" "PublishStatus" NOT NULL DEFAULT 'Published',
    "type" TEXT NOT NULL DEFAULT 'Focus',
    "today_focus" TEXT,
    "all_board" TEXT,
    "abc" TEXT,
    "ab_ac_bc" TEXT,
    "d4" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "vip_numbers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "monthly_follow_images" (
    "id" TEXT NOT NULL,
    "key_name" TEXT NOT NULL,
    "country_type" "CountryCode" NOT NULL,
    "segment" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "image_url" TEXT NOT NULL,
    "document_name" TEXT NOT NULL,
    "month" TEXT NOT NULL DEFAULT 'November 2026',
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "monthly_follow_images_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "monthly_follow_numbers" (
    "id" TEXT NOT NULL,
    "country" "CountryCode" NOT NULL DEFAULT 'malaysia',
    "segment" TEXT NOT NULL DEFAULT 'mpt',
    "month" TEXT NOT NULL DEFAULT 'November 2026',
    "date_label" TEXT NOT NULL,
    "number" TEXT NOT NULL,
    "sort_order" INTEGER NOT NULL DEFAULT 0,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "monthly_follow_numbers_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "draw_results" (
    "id" TEXT NOT NULL,
    "country" TEXT NOT NULL,
    "country_type" "CountryCode" NOT NULL,
    "provider" TEXT NOT NULL,
    "segment" TEXT NOT NULL,
    "type" TEXT NOT NULL DEFAULT '4D',
    "draw_date" TEXT NOT NULL,
    "first_prize" TEXT NOT NULL,
    "second_prize" TEXT NOT NULL,
    "third_prize" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "prize" TEXT NOT NULL,
    "filter_category" TEXT,
    "proof_url" TEXT,
    "document_name" TEXT,
    "caption" TEXT NOT NULL DEFAULT '',
    "is_latest" BOOLEAN NOT NULL DEFAULT true,
    "status" "PublishStatus" NOT NULL DEFAULT 'Published',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "draw_results_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "winning_proofs" (
    "id" TEXT NOT NULL,
    "country" "CountryCode" NOT NULL,
    "segment" TEXT,
    "date" TEXT NOT NULL,
    "market" TEXT NOT NULL,
    "predicted" TEXT NOT NULL,
    "result" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "badge_color" TEXT NOT NULL DEFAULT '#00E676',
    "proof_url" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "winning_proofs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "audience" TEXT NOT NULL DEFAULT 'All Countries',
    "scheduled_at" TEXT NOT NULL DEFAULT '—',
    "sent_at" TEXT NOT NULL DEFAULT '—',
    "status" "NotificationStatus" NOT NULL DEFAULT 'Sent',
    "icon_type" TEXT NOT NULL DEFAULT 'prediction',
    "icon_color" TEXT NOT NULL DEFAULT '#FFD54F',
    "created_by_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "app_contents" (
    "id" TEXT NOT NULL,
    "content_type" "ContentType" NOT NULL,
    "title" TEXT NOT NULL,
    "content" TEXT NOT NULL,
    "logo_url" TEXT,
    "updated_at" TIMESTAMP(3) NOT NULL,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "app_contents_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "app_settings" (
    "id" TEXT NOT NULL DEFAULT 'default',
    "support_email" TEXT NOT NULL DEFAULT 'support@vbr.com',
    "maintenance_mode" BOOLEAN NOT NULL DEFAULT false,
    "app_version" TEXT NOT NULL DEFAULT '1.0.0',
    "current_date_str" TEXT NOT NULL DEFAULT '16 / 11 / 26',
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "app_settings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "admin_role_configs" (
    "id" TEXT NOT NULL,
    "role_key" "UserRole" NOT NULL,
    "role_name" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "updated_at" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "admin_role_configs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "admin_activity_logs" (
    "id" TEXT NOT NULL,
    "activity" TEXT NOT NULL,
    "country" TEXT NOT NULL DEFAULT 'All Countries',
    "by_name" TEXT NOT NULL DEFAULT 'Admin',
    "by_user_id" TEXT,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "admin_activity_logs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_display_id_key" ON "users"("display_id");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_key" ON "users"("email");

-- CreateIndex
CREATE UNIQUE INDEX "users_phone_key" ON "users"("phone");

-- CreateIndex
CREATE INDEX "users_role_idx" ON "users"("role");

-- CreateIndex
CREATE INDEX "users_last_login_at_idx" ON "users"("last_login_at");

-- CreateIndex
CREATE INDEX "refresh_tokens_user_id_idx" ON "refresh_tokens"("user_id");

-- CreateIndex
CREATE INDEX "user_login_logs_user_id_logged_in_at_idx" ON "user_login_logs"("user_id", "logged_in_at");

-- CreateIndex
CREATE INDEX "user_login_logs_logged_in_at_idx" ON "user_login_logs"("logged_in_at");

-- CreateIndex
CREATE UNIQUE INDEX "predictions_segment_key" ON "predictions"("segment");

-- CreateIndex
CREATE INDEX "predictions_country_status_idx" ON "predictions"("country", "status");

-- CreateIndex
CREATE INDEX "vip_numbers_country_type_status_idx" ON "vip_numbers"("country_type", "status");

-- CreateIndex
CREATE UNIQUE INDEX "vip_numbers_segment_type_key" ON "vip_numbers"("segment", "type");

-- CreateIndex
CREATE UNIQUE INDEX "monthly_follow_images_key_name_key" ON "monthly_follow_images"("key_name");

-- CreateIndex
CREATE INDEX "monthly_follow_images_country_type_segment_idx" ON "monthly_follow_images"("country_type", "segment");

-- CreateIndex
CREATE INDEX "monthly_follow_numbers_country_segment_month_idx" ON "monthly_follow_numbers"("country", "segment", "month");

-- CreateIndex
CREATE INDEX "draw_results_country_type_segment_type_status_idx" ON "draw_results"("country_type", "segment", "type", "status");

-- CreateIndex
CREATE INDEX "winning_proofs_country_idx" ON "winning_proofs"("country");

-- CreateIndex
CREATE INDEX "notifications_audience_status_idx" ON "notifications"("audience", "status");

-- CreateIndex
CREATE UNIQUE INDEX "app_contents_content_type_key" ON "app_contents"("content_type");

-- CreateIndex
CREATE UNIQUE INDEX "admin_role_configs_role_key_key" ON "admin_role_configs"("role_key");

-- CreateIndex
CREATE INDEX "admin_activity_logs_created_at_idx" ON "admin_activity_logs"("created_at");

-- AddForeignKey
ALTER TABLE "refresh_tokens" ADD CONSTRAINT "refresh_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_login_logs" ADD CONSTRAINT "user_login_logs_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_created_by_id_fkey" FOREIGN KEY ("created_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "admin_activity_logs" ADD CONSTRAINT "admin_activity_logs_by_user_id_fkey" FOREIGN KEY ("by_user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

