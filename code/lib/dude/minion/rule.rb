require_relative 'agent'
require_relative 'clock'
require_relative 'refusal'
require_relative '../dudes/address'
require_relative '../dudes/talk/gate'

module Dude
  class Minion
    class Rule
      TIME_UP = 'time is up: stop now, report what is done and ' \
                'what is left. Tell the dude: BABY STEPS, cut the job ' \
                'smaller and send a new minion'

      def initialize(desk)
        @desk = desk
      end

      def reason(data)
        name = @desk.name(data['session_id'])
        return unless name

        talk(data, name) || dude_reason(data, name)
      end

      private

      def talk(data, name)
        return unless data['tool_name'] == 'SendMessage'

        input = data['tool_input']
        to = Dudes::Address.call(input['to'])
        reason = Dudes::Talk::Gate.new(name, to, text(input)).reason
        "failed: #{reason}" if reason
      end

      def text(input) = input['message'] || input['content']

      def dude_reason(data, name)
        return refusal(data, name) unless data.key?('agent_id')

        TIME_UP if late?(data, name)
      end

      def refusal(data, name)
        return if own?(data, name) || free_read?(data)
        return if picture_read?(data, name)
        return agent_reason(data) if data['tool_name'] == 'Agent'

        Refusal.new(data['tool_name']).reason
      end

      def own?(data, name)
        @desk.own(name).local?(data['tool_name'], data['tool_input'])
      end

      def free_read?(data)
        data['tool_name'] == 'Read' &&
          @desk.path(data.dig('tool_input', 'file_path'), data['cwd']).free?
      end

      def picture_read?(data, name)
        data['tool_name'] == 'Read' && @desk.pictures.include?(name) &&
          @desk.path(data.dig('tool_input', 'file_path'), data['cwd']).picture?
      end

      def agent_reason(data)
        Agent.new(data['tool_input'], @desk.definitions(data['cwd'])).reason
      end

      def late?(data, name)
        return false if Refusal.new(data['tool_name']).free?

        log = @desk.log(data.fetch('transcript_path'), data['agent_id'])
        Clock.new(log, @desk.limit(name)).late?
      end
    end
  end
end
