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

  describe "GET /license_plans/new" do
    it "returns http success" do
      get new_license_plan_path
      expect(response).to be_success_with_view_check('new')
    end
  end

  describe "GET /license_plans/:id/edit" do
    let(:license_plan_record) { create(:license_plan, user: user) }

    it "returns http success" do
      get edit_license_plan_path(license_plan_record)
      expect(response).to be_success_with_view_check('edit')
    end
  end

  describe "POST /license_plans" do
    it "creates a new license_plan" do
      post license_plans_path, params: { license_plan: attributes_for(:license_plan) }
      expect(response).to be_success_with_view_check
    end
  end


  describe "PATCH /license_plans/:id" do
    let(:license_plan_record) { create(:license_plan, user: user) }

    it "updates the license_plan" do
      patch license_plan_path(license_plan_record), params: { license_plan: attributes_for(:license_plan) }
      expect(response).to be_success_with_view_check
    end
  end
end
