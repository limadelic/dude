require_relative '../dudes/park'
require_relative '../dudes/resume_flags'
require_relative '../dudes/route'
require_relative '../dudes/start'
require_relative '../dudes/start_folder'
require_relative '../dudes/unpark'
require_relative '../helpers/attempt'
require_relative '../refusal'
require_relative 'failed'
require_relative 'folder_mode'
require_relative 'named'
require_relative 'respawn_mode'
require_relative 'typed'

module Dude
  module Guide
    class OnDude
      include Named

      PROMPTS = 'This starts %s with permission prompts on: it asks you ' \
        'before it makes a change that you did not allow yet. y/n'
      FREE_TAIL = 'with no permission prompts: it changes files and runs ' \
        'commands without asking you. y/n'
      FREE = "This starts %s #{FREE_TAIL}"
      MODE = 'This starts %s in the permission mode %s. y/n'
      UNKNOWN = 'This starts %s. dude does not know its permission mode and ' \
        'passes none: Claude starts with its own settings. y/n'

      def initialize(words)
        @words = words
      end

      def question
        asked { answer }
      end

      private

      def answer
        dude = check
        @route = route(dude)
        no_folder unless @route.cwd || @route.stopped || @route.parked
        start_mode(dude)
      end

      def start_mode(dude)
        list = flags(dude)
        return respawn(list) if @route.stopped

        mode(list)
      end

      def respawn(list)
        saved = RespawnMode.saved(list)
        return mode(list) if saved.nil? || saved == folder_mode

        RespawnMode.new(name, saved, folder_mode).question
      end

      def verb = 'on'

      def check
        refuse(Typed.refusal(@words)) unless name

        target.tap { |dude| check_dude(dude) }
      rescue Refusal => e
        raise Failed, "#{e.message}\n"
      end

      def check_dude(dude)
        no_session unless dude.id
        already if route(dude).live
      end

      def already = raise(Failed.new("#{name} is on already\n", 0))

      def no_session = raise(Failed, "#{Helpers::Attempt.line(name)}\n")

      def no_folder = raise(Dudes::Claude::Failed, 'no folder')

      def route(dude)
        folder = Dudes::StartFolder.of(name, dude.dom, registry)
        Dudes::Route.new(name, dude.id, folder, Dudes::Parked.new)
      end

      def flags(dude)
        row = @route.stopped
        return Array(Dudes::ResumeFlags.job_flags(row['sessionId'])) if row
        return unparked(@route) if @route.parked

        Dudes::ResumeFlags.flags(name, registry, dude.id)
      end

      def unparked(found)
        Dudes::Unpark.new(name, Dudes::Parked.new, found.cwd, registry)
          .flags(found.parked)
      end

      def mode(list)
        return format(FREE, name) if list.include?(Dudes::Start::SKIP)

        format_mode(Dudes::ResumeFlags.mode_of(list) || folder_mode)
      end

      def folder_mode
        cwd = @route.cwd
        return Dudes::ResumeFlags.default_mode unless cwd

        FolderMode.new(cwd).mode || Dudes::ResumeFlags.default_mode
      end

      def format_mode(word)
        return format(UNKNOWN, name) if word == :unknown
        return format(PROMPTS, name) if word == 'default'
        return format(FREE, name) if word == Dudes::ResumeFlags::BYPASS

        format(MODE, name, word)
      end
    end
  end
end
