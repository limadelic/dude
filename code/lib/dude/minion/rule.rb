require_relative 'bash/again'
require_relative 'agent'
require_relative 'bash/cards'
require_relative 'bash/hard_kill'
require_relative 'bash/loops'
require_relative 'bash/shell'
require_relative '../dudes/talk/loops/guard'
require_relative '../dudes/talk/loops/human'
require_relative 'definitions'
require_relative 'owner'
require_relative 'refusal'
require_relative 'own'
require_relative 'path'
require_relative 'stint'
require_relative '../dudes/talk/address'
require_relative '../dudes/talk/gate'

module Dude
  class Minion
    class Rule
      Address = Dudes::Talk::Address
      Bash = Minion::Bash
      Again = Bash::Again
      Cards = Bash::Cards
      Gate = Dudes::Talk::Gate
      Guard = Dudes::Talk::Loops::Guard
      HardKill = Bash::HardKill
      Human = Dudes::Talk::Loops::Human
      Loops = Bash::Loops
      Own = Minion::Own
      Path = Minion::Path
      Shell = Bash::Shell

      TIME_UP = 'time is up: one Read is free, then stop and report ' \
                'what is done and what is left. The dude sends a smaller ' \
                'job, never the same one'

      PROMPT = 'no prompt for a minion: use one plain command per call, ' \
               'or report it to your owner'

      def initialize(desk, definitions: Definitions)
        @desk = desk
        @definitions = definitions
      end

      def reason(data)
        name = @desk.name(data['session_id'])
        return unless name
        return prompt(data) if data['hook_event_name'] == 'PermissionRequest'

        talk(data, name) || cards(data, name) || cron(data) ||
          loops(data) || dude_reason(data, name)
      end

      def hard_kill(data)
        name = @desk.name(data['session_id'])
        return unless name && data.key?('agent_id')

        left = @desk.left(name, data.fetch('transcript_path'), data['agent_id'])
        HardKill.new(data, left).input
      end

      private

      def talk(data, name)
        return unless data['tool_name'] == 'SendMessage'

        input = data['tool_input']
        to = Address.call(input['to'])
        Gate.new(name, to, text(input)).reason
      end

      def cards(data, name) = Cards.new(@desk.cards, name, data).reason

      def cron(data)
        Guard.new(data, Human.new(data['transcript_path'])).reason
      end

      def loops(data)
        Loops.new(data, Human.new(data['transcript_path'])).reason
      end

      def text(input) = input['message'] || input['content']

      def prompt(data)
        PROMPT if data.key?('agent_id')
      end

      def dude_reason(data, name)
        return refusal(data, name) unless data.key?('agent_id')

        return TIME_UP if late?(data, name)

        Shell.new(data).reason
      end

      def refusal(data, name)
        return if own?(data, name) || free_read?(data)
        return if picture_read?(data, name)
        return agent(data, name) if data['tool_name'] == 'Agent'

        Refusal.new(data['tool_name']).reason
      end

      def agent(data, name)
        prompt = data.dig('tool_input', 'prompt')
        jobs = @desk.jobs(data['transcript_path'], prompt)
        Again.new(jobs).reason || agent_reason(data, name)
      end

      def own?(data, name)
        Own.new(name).local?(data['tool_name'], data['tool_input'])
      end

      def free_read?(data)
        data['tool_name'] == 'Read' &&
          Path.new(data.dig('tool_input', 'file_path'), data['cwd']).free?
      end

      def picture_read?(data, name)
        data['tool_name'] == 'Read' && @desk.pictures.include?(name) &&
          Path.new(data.dig('tool_input', 'file_path'), data['cwd']).picture?
      end

      def agent_reason(data, name)
        input = data['tool_input']
        definitions = @definitions.new(@desk.home, data['cwd'])
        text = definitions.text(input['subagent_type'])
        Agent.new(input, text).reason || Owner.new(input, name, text).reason
      end

      def late?(data, name)
        return false if Refusal.new(data['tool_name']).free?

        log = @desk.log(data.fetch('transcript_path'), data['agent_id'])
        stint = Stint.new(log, @desk.limit(name))
        stint.late? && !stint.spare?(data['tool_name'], data['tool_use_id'])
      end
    end
  end
end
