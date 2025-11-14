require 'rails_helper'

RSpec.describe UserPolicy, type: :policy do
  subject { described_class }

  let(:admin) { create(:user, :admin) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe "#index?" do
    it "allows admin" do
      expect(subject.new(admin, User).index?).to be true
    end

    it "denies regular user" do
      expect(subject.new(user, User).index?).to be false
    end
  end

  describe "#show?" do
    it "allows admin to see any user" do
      expect(subject.new(admin, other_user).show?).to be true
    end

    it "allows user to see own profile" do
      expect(subject.new(user, user).show?).to be true
    end

    it "denies user to see other users" do
      expect(subject.new(user, other_user).show?).to be false
    end
  end

  describe "#create? and #new?" do
    it "allows admin" do
      expect(subject.new(admin, User).create?).to be true
      expect(subject.new(admin, User).new?).to be true
    end

    it "denies regular user" do
      expect(subject.new(user, User).create?).to be false
      expect(subject.new(user, User).new?).to be false
    end
  end

  describe "#update? and #edit?" do
    it "allows admin to update any user" do
      expect(subject.new(admin, other_user).update?).to be true
      expect(subject.new(admin, other_user).edit?).to be true
    end

    it "allows user to update own profile" do
      expect(subject.new(user, user).update?).to be true
      expect(subject.new(user, user).edit?).to be true
    end

    it "denies user to update other users" do
      expect(subject.new(user, other_user).update?).to be false
      expect(subject.new(user, other_user).edit?).to be false
    end
  end

  describe "#destroy?" do
    it "allows admin" do
      expect(subject.new(admin, other_user).destroy?).to be true
    end

    it "denies regular user" do
      expect(subject.new(user, other_user).destroy?).to be false
    end
  end

  describe "#toggle_role?" do
    it "allows admin" do
      expect(subject.new(admin, other_user).toggle_role?).to be true
    end

    it "denies regular user" do
      expect(subject.new(user, other_user).toggle_role?).to be false
    end
  end

  describe "#import?" do
    it "allows admin" do
      expect(subject.new(admin, User).import?).to be true
    end

    it "denies regular user" do
      expect(subject.new(user, User).import?).to be false
    end
  end

  describe "Scope" do
    let!(:user1) { create(:user) }
    let!(:user2) { create(:user) }
    let!(:admin_user) { create(:user, :admin) }

    context "for admin" do
      it "returns all users" do
        expect(Pundit.policy_scope(admin, User)).to include(user1, user2, admin_user, admin)
      end
    end

    context "for regular user" do
      it "returns only own user" do
        expect(Pundit.policy_scope(user1, User)).to eq([user1])
      end
    end
  end
end

