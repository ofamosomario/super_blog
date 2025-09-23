# frozen_string_literal: true

require "rails_helper"

RSpec.describe Post, type: :model do
  subject(:post) { build(:post) }

  describe "associations" do
    it { is_expected.to belong_to(:user).required }
    it { is_expected.to have_many(:rates).dependent(:destroy) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:body) }
    it { is_expected.to validate_presence_of(:ip_address) }
  end

  describe "database schema" do
    it { is_expected.to have_db_column(:title).of_type(:string) }
    it { is_expected.to have_db_column(:body).of_type(:text) }
    it { is_expected.to have_db_column(:ip_address).of_type(:inet) }
    it { is_expected.to have_db_column(:user_id) }
    it { is_expected.to have_db_index(:user_id) }
  end
end
