require 'rails_helper'

RSpec.describe User, type: :model do
  describe "factory" do
    it "has a valid factory" do
      expect(build(:user)).to be_valid
    end
  end

  describe "validations" do
    it { should validate_presence_of(:full_name) }
    it { should validate_length_of(:full_name).is_at_least(3) }

    it "validates avatar_image format when present" do
      user = build(:user, avatar_image: "not_a_url")
      expect(user).not_to be_valid
      expect(user.errors[:avatar_image]).to include("is invalid")
    end

    it "allows blank avatar_image" do
      user = build(:user, avatar_image: "")
      expect(user).to be_valid
    end
  end

  describe "enum role" do
    it { should define_enum_for(:role).with_values(user: 0, admin: 1) }
  end

  describe "default values" do
    it "sets default role to user" do
      user = User.new
      expect(user.role).to eq("user")
    end
  end
end

