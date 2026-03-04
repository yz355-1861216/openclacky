require 'rails_helper'

RSpec.describe "Pages", type: :request do

  # Uncomment this if controller need authentication
  # let(:user) { last_or_create(:user) }
  # before { sign_in_as(user) }

  describe "GET /pages/creator" do
    it "returns http success" do
      get creator_pages_path
      expect(response).to be_success_with_view_check('creator')
    end
  end


  describe "GET /pages/download" do
    it "returns http success" do
      get download_pages_path
      expect(response).to be_success_with_view_check('download')
    end
  end

end
