require_relative 'claude_stub_helpers'

module CompactWrite
  include ClaudeStubHelpers

  TAB = "\t"
  REPLY = /\A(\d+) (\S) /

  def write_model_reply(rows)
    raise 'no @roster tag: refusing to run on the real home' unless @home

    replies = rows.map { |row| "#{reply_line(row.first.strip)}\n" }
    write_bin('reply.txt', replies.join)
    write_bin('claude', model_stub, 0o755)
  end

  def remember_local(path)
    @saved_locals ||= {}
    @saved_locals[path] = File.binread(local_file(path))
  end

  def local_unchanged(path)
    was = @saved_locals.fetch(path)
    now = File.binread(local_file(path))
    raise "Local #{path} changed from:\n#{was}\nto:\n#{now}" unless now == was
  end

  private

  def reply_line(text)
    text.sub(REPLY) { "#{Regexp.last_match.captures.join(TAB)}#{TAB}" }
  end

  def local_file(path)
    File.join(@home, path)
  end

  def model_stub
    <<~SH
      #!/bin/sh
      case "$*" in
        "agents --all --json") cat '#{File.join(@bin, 'all.json')}' ;;
        "agents --json") cat '#{File.join(@bin, 'live.json')}' ;;
        -p*) cat '#{File.join(@bin, 'reply.txt')}' ;;
        *) echo '[]' ;;
      esac
    SH
  end
end
