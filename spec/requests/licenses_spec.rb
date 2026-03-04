require 'rails_helper'

RSpec.describe "Licenses", type: :request do

  let(:user) { last_or_create(:user) }
  let(:license_plan) { create(:license_plan, user: user) }
  before { sign_in_as(user) }

  describe "GET /licenses" do
    it "returns http success" do
      get licenses_path
      expect(response).to be_success_with_view_check('index')
    end
  end

  describe "GET /licenses/:id" do
    let(:license_record) { create(:license, license_plan: license_plan) }

    it "returns http success" do
      get license_path(license_record)
      expect(response).to be_success_with_view_check('show')
    end
  end

  describe "GET /licenses/new" do
    it "returns http success" do
      get new_license_path(license_plan_id: license_plan.id)
      expect(response).to be_success_with_view_check('new')
    end
  end

  describe "POST /licenses" do
    it "creates a new license" do
      post licenses_path, params: { license: { license_plan_id: license_plan.id, count: 1 } }
      expect(response).to redirect_to(license_plan_path(license_plan))
    end
  end
end
