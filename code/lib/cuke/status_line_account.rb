require 'fileutils'
require 'json'

module Cuke
  module StatusLineAccount
    def self.account_path
      File.join(Dir.home, '.claude.json')
    end

    def self.map_path
      File.join(Dir.home, '.claude', 'dude', 'accounts.json')
    end

    def self.write_account(email, type = 'claude_max')
      account = { 'emailAddress' => email, 'organizationType' => type }
      File.write(account_path, JSON.generate('oauthAccount' => account))
    end

    def self.write_marks(marks)
      FileUtils.mkdir_p(File.dirname(map_path))
      File.write(map_path, JSON.generate(marks))
    end

    def self.rendered
      world = Cuke::StatusLine.world
      out = world.dude(
        'status_line', stdin: world.status_json, chdir: world.status_dir
      )
      out.strip
    end

    def self.mark_after(mark, section)
      out = rendered
      before = Cuke::StatusLineResult.new(out)[section].cleaned.delete('[]')
      line = ::Dude::StatusLine::Format.strip(out)
      return if line.include?("#{before} #{mark}")

      raise "Expected '#{mark}' after '#{before}', got: #{line}"
    end

    def self.line_without(text)
      line = ::Dude::StatusLine::Format.strip(rendered)
      raise "Expected no '#{text}', got: #{line}" if line.include?(text)
    end

    def self.same_as_no_account
      with_account = rendered
      File.delete(account_path)
      without = rendered
      return if with_account == without

      raise "Expected no-account line #{without}, got #{with_account}"
    end
  end
end
