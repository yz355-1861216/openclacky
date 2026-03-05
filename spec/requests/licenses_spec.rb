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

  # Write operations are now admin-only — user routes are read-only
end
