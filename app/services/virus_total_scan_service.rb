require 'faraday'

class VirusTotalScanService
  VIRUSTOTAL_API_URL = 'https://www.virustotal.com/api/v3'

  attr_reader :skill, :skill_version, :errors

  def initialize(skill, skill_version)
    @skill = skill
    @skill_version = skill_version
    @errors = []
    @api_key = ENV['VIRUSTOTAL_API_KEY']
  end

  def call
    return { result: 'skipped', reason: 'No API key configured' } unless @api_key

    skill.update!(safety_status: 'scanning')

    # Submit files for scanning
    scan_id = submit_files
    return { result: 'error', reason: 'Failed to submit files' } unless scan_id

    # Poll for results (will be done by background job)
    { result: 'pending', scan_id: scan_id }
  rescue => e
    @errors << e.message
    { result: 'error', reason: e.message }
  end

  def check_results(scan_id)
    response = client.get("/analyses/#{scan_id}")
    return nil unless response.success?

    data = JSON.parse(response.body)
    status = data.dig('data', 'attributes', 'status')

    return nil if status == 'queued'

    stats = data.dig('data', 'attributes', 'stats')
    malicious = stats['malicious'].to_i
    suspicious = stats['suspicious'].to_i

    result = if malicious > 0
      'malicious'
    elsif suspicious > 2
      'suspicious'
    else
      'harmless'
    end

    # Save report
    SkillSafetyReport.create!(
      skill: skill,
      skill_version: skill_version,
      scanner: 'virustotal',
      result: result,
      raw_data: data,
      scanned_at: Time.current
    )

    # Update skill safety status
    skill.update!(safety_status: result)

    result
  end

  private

  def submit_files
    # Combine all files into a single archive for scanning
    content = skill_version.skill_files.map(&:content).join("\n")

    response = client.post('/files') do |req|
      req.headers['x-apikey'] = @api_key
      req.body = { file: content }
    end

    return nil unless response.success?

    data = JSON.parse(response.body)
    data.dig('data', 'id')
  end

  def client
    @client ||= Faraday.new(url: VIRUSTOTAL_API_URL) do |f|
      f.request :multipart
      f.request :url_encoded
      f.adapter Faraday.default_adapter
    end
  end
end
