module ApplicationHelper
  def file_icon_for(path)
    ext = File.extname(path).downcase
    case ext
    when '.json', '.yml', '.yaml', '.toml' then 'file-json'
    when '.md', '.txt', '.rst' then 'file-text'
    when '.png', '.jpg', '.jpeg', '.gif', '.svg', '.ico' then 'image'
    when '.js', '.ts', '.rb', '.py', '.sh' then 'file-code'
    else 'file'
    end
  end
end
