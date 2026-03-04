require 'rails_helper'

RSpec.describe "Api::V1::Licenses", type: :request do
  let(:user) { last_or_create(:user) }
  let(:skill) { create(:skill, user: user, encrypted: true, version: "1.0.0") }
  let(:license_plan) { create(:license_plan, user: user, skill_ids: [skill.id.to_s]) }
  let(:license) { create(:license, license_plan: license_plan, status: 'unused') }

  describe "POST /api/v1/licenses/activate" do
    context "with valid parameters" do
      it "activates the license" do
        post api_v1_licenses_activate_path, params: {
          license_key: license.key,
          device_id: "test-device-001",
          device_info: { os: "macOS", version: "14.0" }
        }
        
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json['status']).to eq('success')
        expect(json['data']['license_key']).to eq(license.key)
        expect(json['data']['skills']).to be_present
      end
    end

    context "with missing parameters" do
      it "returns error" do
        post api_v1_licenses_activate_path, params: { license_key: license.key }
        
        expect(response).to have_http_status(:bad_request)
        json = JSON.parse(response.body)
        expect(json['status']).to eq('error')
      end
    end

    context "with invalid license key" do
      it "returns not found" do
        post api_v1_licenses_activate_path, params: {
          license_key: "INVALID-KEY",
          device_id: "test-device-001"
        }
        
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "POST /api/v1/licenses/check_version" do
    let!(:activated_device) do
      license.activated_devices.create!(
        device_id: "test-device-001",
        activated_at: Time.current,
        last_seen_at: Time.current
      )
    end

    before do
      license.update!(status: 'active')
    end

    context "with valid parameters" do
      it "checks for updates" do
        post api_v1_licenses_check_version_path, params: {
          license_key: license.key,
          device_id: "test-device-001",
          current_versions: { skill.id.to_s => "0.9.0" }
        }
        
        expect(response).to have_http_status(:success)
        json = JSON.parse(response.body)
        expect(json['status']).to eq('success')
        expect(json['updates_available']).to eq(true)
      end
    end

    context "with unactivated device" do
      it "returns forbidden" do
        post api_v1_licenses_check_version_path, params: {
          license_key: license.key,
          device_id: "unactivated-device",
          current_versions: {}
        }
        
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
