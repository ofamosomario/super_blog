# frozen_string_literal: true

require "rails_helper"

RSpec.describe Rate, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:post) }
  end

  describe "validations" do
    subject { create(:rate) }

    it { is_expected.to validate_presence_of(:user) }
    it { is_expected.to validate_presence_of(:post) }

    it do
      is_expected
        .to validate_inclusion_of(:value)
        .in_range(1..5)
        .with_message("must be between 1 and 5")
    end

    it do
      is_expected
        .to validate_uniqueness_of(:user_id)
        .scoped_to(:post_id)
        .with_message("can only rate a post once")
    end
  end

  describe "#post_average_rating" do
    let(:post_record) { create(:post) }

    it "returns the average with 2 decimal places when there are multiple ratings" do
      create(:rate, post: post_record, user: create(:user), value: 5)
      create(:rate, post: post_record, user: create(:user), value: 4)

      rate = post_record.rates.first
      expect(rate.post_average_rating).to eq(4.5)
    end

    it "returns the correct average with several ratings" do
      create(:rate, post: post_record, user: create(:user), value: 5)
      create(:rate, post: post_record, user: create(:user), value: 3)
      create(:rate, post: post_record, user: create(:user), value: 4)

      rate = post_record.rates.first
      expect(rate.post_average_rating).to eq(4.0)
    end

    it "works with a single rating" do
      create(:rate, post: post_record, user: create(:user), value: 3)

      rate = post_record.rates.first
      expect(rate.post_average_rating).to eq(3.0)
    end
  end
end
