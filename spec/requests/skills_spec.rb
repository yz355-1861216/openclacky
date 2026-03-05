require 'rails_helper'

RSpec.describe "Skills", type: :request do

  let(:user) { last_or_create(:user) }
  before { sign_in_as(user) }

  describe "GET /skills" do
    it "returns http success" do
      get skills_path
      expect(response).to be_success_with_view_check('index')
    end
  end

  describe "GET /skills/new" do
    it "returns http success" do
      get new_skill_path
      expect(response).to be_success_with_view_check('new')
    end
  end

  describe "GET /skills/:id/edit" do
    let(:skill_record) { create(:skill, user: user) }

    it "returns http success" do
      get edit_skill_path(skill_record)
      expect(response).to be_success_with_view_check('edit')
    end
  end

  describe "POST /skills" do
    it "returns error without file upload" do
      post skills_path, params: { skill: attributes_for(:skill) }
      # Skills require a file upload — without one, the form is re-rendered with 422
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end


  describe "PATCH /skills/:id" do
    let(:skill_record) { create(:skill, user: user) }

    it "updates the skill" do
      patch skill_path(skill_record), params: { skill: attributes_for(:skill) }
      expect(response).to be_success_with_view_check
    end
  end
end
