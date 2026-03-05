class SkillVersionDiffService
  attr_reader :old_version, :new_version

  def initialize(old_version, new_version)
    @old_version = old_version
    @new_version = new_version
  end

  def call
    {
      added: added_files,
      removed: removed_files,
      changed: changed_files,
      summary: generate_summary
    }
  end

  private

  def old_files
    @old_files ||= old_version.skill_files.index_by(&:path)
  end

  def new_files
    @new_files ||= new_version.skill_files.index_by(&:path)
  end

  def added_files
    new_files.keys - old_files.keys
  end

  def removed_files
    old_files.keys - new_files.keys
  end

  def changed_files
    (old_files.keys & new_files.keys).select do |path|
      old_files[path].content != new_files[path].content
    end
  end

  def generate_summary
    "#{added_files.size} added, #{removed_files.size} removed, #{changed_files.size} changed"
  end
end
