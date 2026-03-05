require 'rails_helper'

RSpec.describe "License plans", type: :request do

  let(:user) { last_or_create(:user) }
  before { sign_in_as(user) }

  describe "GET /license_plans" do
    it "returns http success" do
      get license_plans_path
      expect(response).to be_success_with_view_check('index')
    end
  end

  describe "GET /license_plans/:id" do
    let(:license_plan_record) { create(:license_plan, user: user) }

    it "returns http success" do
      get license_plan_path(license_plan_record)
      expect(response).to be_success_with_view_check('show')
    end
  end

  # Write operations are now admin-only — user routes are read-only
end
