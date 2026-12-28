require 'json'
require_relative '../env'
require_relative '../files'

module Dude
  module StatusLine
    def self.bar_snapshot = BarSnapshot
    def self.id(...) = BarSnapshot.id(...)

    class BarSnapshot
      ID = /\A[A-Za-z0-9-]+\z/

      def self.id = ID

      def self.home = File.join(Env.claude, 'dude', 'bars')

      def self.save(session, json, window, log = {}, dir = home, models: {})
        id = usable_id(session)
        return unless id

        Files.save(
          File.join(dir, "#{id}.json"), snapshot(json, window, log, models)
        )
      rescue SystemCallError
        nil
      end

      def self.usable_id(session)
        id = session['session_id'] if session.is_a?(Hash)
        id if id.is_a?(String) && ID.match?(id)
      end

      def self.snapshot(json, window, log, models)
        {
          'input' => json, 'window' => window,
          'log' => log, 'models' => models
        }
      end

      def self.read(id, dir = home)
        return unless id.is_a?(String) && ID.match?(id)

        Files.json(File.join(dir, "#{id}.json"))
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
