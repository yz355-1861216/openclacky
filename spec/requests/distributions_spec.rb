require 'rails_helper'

RSpec.describe "Distributions", type: :request do

  let(:user) { last_or_create(:user) }
  before { sign_in_as(user) }

  describe "GET /distributions" do
    it "returns http success" do
      get distributions_path
      expect(response).to be_success_with_view_check('index')
    end
  end

  describe "GET /distributions/:id" do
    let(:distribution_record) { create(:distribution, user: user) }

    it "returns http success" do
      get distribution_path(distribution_record)
      expect(response).to be_success_with_view_check('show')
    end
  end

  describe "GET /distributions/new" do
    it "returns http success" do
      get new_distribution_path
      expect(response).to be_success_with_view_check('new')
    end
  end

  describe "GET /distributions/:id/edit" do
    let(:distribution_record) { create(:distribution, user: user) }

    it "returns http success" do
      get edit_distribution_path(distribution_record)
      expect(response).to be_success_with_view_check('edit')
    end
  end

  describe "POST /distributions" do
    it "creates a new distribution" do
      post distributions_path, params: { distribution: attributes_for(:distribution) }
      expect(response).to be_success_with_view_check
    end
  end


  describe "PATCH /distributions/:id" do
    let(:distribution_record) { create(:distribution, user: user) }

    it "updates the distribution" do
      patch distribution_path(distribution_record), params: { distribution: attributes_for(:distribution) }
      expect(response).to be_success_with_view_check
    end
  end
end
