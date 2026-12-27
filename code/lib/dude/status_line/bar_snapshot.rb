require 'json'
require_relative '../json_file'

module Dude
  module StatusLine
    class BarSnapshot
      ID = /\A[A-Za-z0-9-]+\z/

      def self.home = File.join(Dir.home, '.claude', 'dude', 'bars')

      def self.save(session, json, window, log = {}, dir = home,
        models: {}, files: JsonFile)
        id = usable_id(session)
        return unless id

        files.new(File.join(dir, "#{id}.json"))
          .write(snapshot(json, window, log, models))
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

      def self.read(id, dir = home, files: JsonFile)
        return unless id.is_a?(String) && ID.match?(id)

        files.new(File.join(dir, "#{id}.json")).read
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
