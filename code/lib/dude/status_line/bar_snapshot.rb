require 'json'
require 'fileutils'

module Dude
  module StatusLine
    class BarSnapshot
      ID = /\A[A-Za-z0-9-]+\z/

      def self.home = File.join(Dir.home, '.claude', 'dude', 'bars')

      def self.save(session, json, window, log = {}, dir = home, models: {})
        id = session['session_id'] if session.is_a?(Hash)
        return unless id.is_a?(String) && ID.match?(id)

        store(File.join(dir, "#{id}.json"), snapshot(json, window, log, models))
      rescue SystemCallError
        nil
      end

      def self.snapshot(json, window, log, models)
        {
          'input' => json, 'window' => window,
          'log' => log, 'models' => models
        }
      end

      def self.store(path, data)
        FileUtils.mkdir_p(File.dirname(path))
        temp = "#{path}.tmp.#{$$}"
        File.write(temp, JSON.generate(data))
        File.rename(temp, path)
      end

      def self.read(id, dir = home)
        return unless id.is_a?(String) && ID.match?(id)

        path = File.join(dir, "#{id}.json")
        JSON.load_file(path) if File.exist?(path)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
