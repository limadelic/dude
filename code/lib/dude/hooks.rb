require_relative 'local/session'
require_relative 'settings/settings_file'
require_relative 'bin'
require_relative 'settings/settings_record'
require_relative 'hooks/recap'
require_relative 'hooks/wiring'

module Dude
  class Hooks
    USAGE = 'Usage: dude hooks [on|off]'.freeze
    WORDS = %w[on off].freeze
    include Wiring

    def initialize(
      bin: Bin.path,
      path: File.join(Local::Session.home, 'settings.json'),
      record: Settings::SettingsRecord.new
    )
      @bin = bin
      @file = Settings::SettingsFile.new(path)
      @record = record
    end

    def run(words)
      abort(USAGE) unless words.size == 1 && WORDS.include?(words[0])
      send(words[0])
    end

    def on?(data = read) = place_all(drop(data, OLD_MINION)) == data

    private

    def read = @file.read || abort('settings.json is not valid JSON')

    def on
      data = read
      return puts('hooks are on already') if on?(data)

      save(data, place_all(drop(data, OLD_MINION)))
      puts 'hooks are on'
    end

    def place_all(data)
      HOOKS.reduce(data) do |acc, h|
        h == RECAP ? recap(acc) { _1.place(_2) } : place(acc, h)
      end
    end

    def drop_all(data) = (HOOKS + [OLD_MINION]).reduce(data) { drop(_1, _2) }

    def recap(data)
      list = groups(data, RECAP.event)
      kept = yield Recap.new(@bin, RECAP), list
      kept == list ? data : put(data, RECAP, kept)
    end

    def save(before, after)
      @file.write(after)
      @record.add_hooks(before, after)
    end

    def off
      data = read
      left = recap(drop_all(data)) { _1.clear(_2) }
      return forget('hooks are off already') if left == data

      @file.write(left)
      forget('hooks are off')
    end

    def forget(words)
      @record.forget_hooks
      puts words
    end

    def place(data, hook)
      list = groups(data, hook.event)
      return put(data, hook, list + [group(hook)]) unless present?(data, hook)

      put(data, hook, list.map { |g| aim(g, hook) })
    end

    def present?(data, hook) =
      groups(data, hook.event).any? { |g| covers?(g, hook) && live?(g, hook) }

    def covers?(group, hook)
      words = group['matcher'].to_s.split('|')
      words.empty? || words.include?('*') || (hook.needs - words).empty?
    end

    def live?(group, hook)
      same = group['matcher'] == hook.matcher
      Array(group['hooks']).any? do |e|
        Hooks.ours?(e, hook) && (same || e['command'] == "#{@bin} #{hook.word}")
      end
    end

    def aim(group, hook)
      return group unless group['matcher'] == hook.matcher && group['hooks']

      entries = group['hooks'].map do |e|
        Hooks.ours?(e, hook) ? e.merge('command' => "#{@bin} #{hook.word}") : e
      end
      group.merge('hooks' => entries)
    end

    def drop(data, hook)
      all = groups(data, hook.event)
      kept = all.filter_map { |g| strip(g, hook) }
      kept == all ? data : put(data, hook, kept)
    end

    def strip(group, hook)
      return group unless group['matcher'] == hook.matcher
      return group unless Array(group['hooks']).any? { Hooks.ours?(_1, hook) }

      entries = group['hooks'].reject { |e| Hooks.ours?(e, hook) }
      entries.empty? ? nil : group.merge('hooks' => entries)
    end

    def put(data, hook, list)
      all = (data['hooks'] || {}).merge(hook.event => list)
      all.delete(hook.event) if list.empty?
      all.empty? ? data.except('hooks') : data.merge('hooks' => all)
    end

    def self.ours?(entry, hook)
      bin, *words = entry['command'].to_s.split
      File.basename(bin.to_s) == 'dude' && words == hook.word.split
    end

    def group(hook)
      command = { 'type' => 'command', 'command' => "#{@bin} #{hook.word}" }
      { 'matcher' => hook.matcher, 'hooks' => [command] }.compact
    end

    def groups(data, event) = (data['hooks'] || {})[event] || []
  end
end
