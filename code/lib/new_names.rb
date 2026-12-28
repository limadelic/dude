require 'json'
require_relative 'dude/shell'
require_relative 'dude/terminal'

class NewNames
  Shell = Dude::Shell
  Terminal = Dude::Terminal
  BASE = '586c0bcf55b5be57e351d350057674efe7648a48'
  NAME = /\AMethod (\S+) /

  def self.check
    cop = %w[bundle exec rubocop --only Eli/MethodName --format json]
    grep = ['git', 'grep', '-hoE', '[A-Za-z0-9_]+', BASE, '--', '*.rb']
    found = new(JSON.parse(run(cop, [0, 1])), run(grep, [0]).lines).lines
    Terminal.puts found
    Terminal.exit 1 if found.any?
  end

  def self.run(command, codes)
    out, err, status = Shell.capture3(*command)
    return out if codes.include?(status.exitstatus)

    Terminal.abort "#{command.join(' ')} failed: #{err.strip}"
  end

  def initialize(report, words)
    @report = report
    @words = words.map { |word| bare(word.strip) }
  end

  def lines
    @report['files'].flat_map { |file| found(file) }
  end

  private

  def found(file)
    file['offenses'].reject { |o| known?(o['message']) }.map do |o|
      "#{file['path']}:#{o['location']['line']} #{o['message']}"
    end
  end

  def known?(message)
    @words.include?(bare(message[NAME, 1]))
  end

  def bare(name)
    name.sub(/\A_+/, '')
  end
end
