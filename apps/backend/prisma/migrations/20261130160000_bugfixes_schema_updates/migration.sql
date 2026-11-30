-- AlterTable
ALTER TABLE "technicians" ADD COLUMN "verification_note" TEXT;

-- AlterTable
ALTER TABLE "bookings" ADD COLUMN "issue_tags" TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN "contact_number" VARCHAR(20),
ADD COLUMN "platform_fee" DECIMAL(10,2) NOT NULL DEFAULT 0,
ADD COLUMN "approved_additional_amount" DECIMAL(10,2);

