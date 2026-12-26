require_relative 'local/session'
require_relative 'settings_file'
require_relative 'bin'
require_relative 'settings_record'

module Dude
  class Hooks
    USAGE = 'Usage: dude hooks [on|off]'.freeze
    WORDS = %w[on off].freeze
    Hook = Struct.new(:event, :matcher, :word, :needs)
    OLD_MINION = Hook.new(
      'PreToolUse', 'Bash|Edit|Write', 'minion dude', %w[Bash Edit Write]
    )
    HOOKS = [
      Hook.new('PreToolUse', nil, 'minion', %w[*]),
      Hook.new('PreCompact', nil, 'recap', %w[auto manual]),
      Hook.new('SessionStart', 'compact', 'recap', %w[compact])
    ].freeze

    def initialize(
      bin: Bin.path,
      path: File.join(Local::Session.home, 'settings.json'),
      record: SettingsRecord.new
    )
      @bin = bin
      @file = SettingsFile.new(path)
      @record = record
    end

    def run(words)
      abort(USAGE) unless words.size == 1 && WORDS.include?(words[0])
      send(words[0])
    end

    private

    def on
      data = @file.read || abort('settings.json is not valid JSON')
      fixed = place_all(drop(data, OLD_MINION))
      return puts('hooks are on already') if fixed == data

      save(data, fixed)
      puts 'hooks are on'
    end

    def place_all(data) = HOOKS.reduce(data) { |acc, h| place(acc, h) }

    def save(before, after)
      @file.write(after)
      @record.add_hooks(before, after)
    end

    def off
      data = @file.read || abort('settings.json is not valid JSON')
      left = (HOOKS + [OLD_MINION]).reduce(data) { |acc, h| drop(acc, h) }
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

    def present?(data, hook)
      groups(data, hook.event).any? { |g| covers?(g, hook) && live?(g, hook) }
    end

    def covers?(group, hook)
      words = group['matcher'].to_s.split('|')
      words.empty? || words.include?('*') || (hook.needs - words).empty?
    end

    def live?(group, hook)
      current = "#{@bin} #{hook.word}"
      exact = group['matcher'] == hook.matcher
      Array(group['hooks']).any? do |e|
        Hooks.ours?(e, hook) && (exact || e['command'] == current)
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
      return data if kept == all

      put(data, hook, kept)
    end

    def strip(group, hook)
      return group unless group['matcher'] == hook.matcher
      return group unless Array(group['hooks']).any? { Hooks.ours?(_1, hook) }

      entries = group['hooks'].reject { |e| Hooks.ours?(e, hook) }
      entries.empty? ? nil : group.merge('hooks' => entries)
    end

    def put(data, hook, list)
      events = data.fetch('hooks', {}).merge(hook.event => list)
      events.delete(hook.event) if list.empty?
      events.empty? ? data.except('hooks') : data.merge('hooks' => events)
    end

    def self.ours?(entry, hook)
      bin, *words = entry['command'].to_s.split
      File.basename(bin.to_s) == 'dude' && words == hook.word.split
    end

    def group(hook)
      command = { 'type' => 'command', 'command' => "#{@bin} #{hook.word}" }
      { 'matcher' => hook.matcher, 'hooks' => [command] }.compact
    end

    def groups(data, event) = data.fetch('hooks', {}).fetch(event, [])
  end
end
