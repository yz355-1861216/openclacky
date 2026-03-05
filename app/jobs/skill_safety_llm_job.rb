class SkillSafetyLlmJob < ApplicationJob
  queue_as :default

  def perform(skill_id, skill_version_id)
    skill = Skill.find(skill_id)
    skill_version = SkillVersion.find(skill_version_id)

    # Get all file contents
    files_content = skill_version.skill_files.map do |file|
      "File: #{file.path}\n#{file.content}\n\n"
    end.join

    prompt = <<~PROMPT
      Analyze the following AI skill code for security issues, malicious behavior, or suspicious patterns.

      #{files_content}

      Respond with one of: harmless, suspicious, malicious
      Include a brief reason for your assessment.
    PROMPT

    # Use LLM streaming pattern
    result_text = ""
    LlmStreamJob.perform_now(
      channel_name: "skill_safety_#{skill_id}",
      prompt: prompt,
      system: "You are a security analyst reviewing AI skill code."
    )

    # Parse LLM response (simplified - in production would need proper streaming handling)
    result = if result_text.downcase.include?('malicious')
      'malicious'
    elsif result_text.downcase.include?('suspicious')
      'suspicious'
    else
      'harmless'
    end

    # Save report
    SkillSafetyReport.create!(
      skill: skill,
      skill_version: skill_version,
      scanner: 'llm',
      result: result,
      raw_data: { response: result_text },
      scanned_at: Time.current
    )

    # Update skill safety status if worse than current
    if result == 'malicious' || (result == 'suspicious' && skill.safety_status == 'harmless')
      skill.update!(safety_status: result)
    end
  end
end
