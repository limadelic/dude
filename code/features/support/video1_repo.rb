require 'fileutils'
require 'open3'

module Video1Repo
  WITH_RUG = %w[words web2 web2a].freeze
  WITHOUT_RUG = %w[README connectives propernames].freeze
  AUTHOR = {
    'GIT_AUTHOR_NAME' => 'human', 'GIT_AUTHOR_EMAIL' => 'human@example.com',
    'GIT_COMMITTER_NAME' => 'human',
    'GIT_COMMITTER_EMAIL' => 'human@example.com'
  }.freeze

  def video1_words = File.join(@root, 'dict')

  def video1_write_words
    FileUtils.mkdir_p(video1_words)
    WITH_RUG.each { File.write(File.join(video1_words, _1), "rug\n") }
    WITHOUT_RUG.each { File.write(File.join(video1_words, _1), "drugstore\n") }
  end

  def video1_shell(line)
    out, err, status = Open3.capture3(
      video1_env.merge(AUTHOR), 'sh', '-c', line, chdir: video1_folder
    )
    record_result(out, err, status)
  end
end
