require_relative '../dudes/park'
require_relative '../dudes/resume_flags'
require_relative '../dudes/route'
require_relative '../dudes/start'
require_relative '../dudes/start_folder'
require_relative '../dudes/unpark'
require_relative 'folder_mode'
require_relative 'respawn_mode'
require_relative 'start_tail'

module Dude
  module Guide
    class StartMode
      def initialize(name, id, dom, registry)
        @name = name
        @id = id
        @dom = dom
        @registry = registry
      end

      def route
        @route ||= Dudes::Route.new(@name, @id, folder, Dudes::Parked.new)
      end

      def routed? = route.cwd || route.stopped || route.parked

      def respawn
        return unless route.stopped

        saved = RespawnMode.saved(list)
        return unless saved && saved != folder_mode

        RespawnMode.new(@name, saved, folder_mode)
      end

      def tail
        respawn ? respawn.tail : StartTail.new(mode).text
      end

      private

      def folder = Dudes::StartFolder.of(@name, @dom, @registry)

      def list = @list ||= flags

      def mode
        return Dudes::ResumeFlags::BYPASS if list.include?(Dudes::Start::SKIP)

        Dudes::ResumeFlags.mode_of(list) || folder_mode
      end

      def flags
        row = route.stopped
        return Array(Dudes::ResumeFlags.job_flags(row['sessionId'])) if row
        return unparked if route.parked

        Dudes::ResumeFlags.flags(@name, @registry, @id)
      end

      def unparked
        Dudes::Unpark.new(@name, Dudes::Parked.new, route.cwd, @registry)
          .flags(route.parked)
      end

      def folder_mode
        cwd = route.cwd
        return Dudes::ResumeFlags.default_mode unless cwd

        FolderMode.new(cwd).mode || Dudes::ResumeFlags.default_mode
      end
    end
  end
end
