# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  describe "associations" do
    it { is_expected.to have_many(:sessions).dependent(:destroy) }
    it { is_expected.to have_many(:posts).dependent(:destroy) }
    it { is_expected.to have_many(:rates).dependent(:destroy) }
  end

  describe "secure password" do
    it { is_expected.to have_secure_password }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:email_address) }

    it "validates uniqueness of email_address case-insensitively" do
      create(:user, email_address: "taken@example.com")
      expect(subject).to validate_uniqueness_of(:email_address).case_insensitive
    end

    it { is_expected.to validate_length_of(:password).is_at_least(6) }

    context "password presence conditional" do
      it "requires password on create" do
        u = build(:user, password: nil)
        expect(u).to be_invalid
        expect(u.errors[:password]).to be_present
      end

      it "does not require password on update if not changing it" do
        u = create(:user, password: "123456789")
        u.email_address = "new@gmail.com"
        expect(u).to be_valid
      end

      it "requires minimum length when changing password on update" do
        u = create(:user, password: "123456789")
        u.password = "123"
        expect(u).to be_invalid
        expect(u.errors[:password]).to be_present
      end
    end
  end

  describe "normalization" do
    it "normalizes email_address by stripping and downcasing" do
      u = build(:user, email_address: "  Mario.Carvalho@gmail.COM ")
      expect(u).to be_valid
      expect(u.email_address).to eq("mario.carvalho@gmail.com")
    end
  end

  describe "database schema" do
    it { is_expected.to have_db_column(:email_address) }
    it { is_expected.to have_db_column(:password_digest).of_type(:string) }
    it { is_expected.to have_db_index(:email_address) }
  end
end
