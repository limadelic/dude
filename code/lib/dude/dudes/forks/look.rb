require_relative '../paint'
require_relative '../../dom/jobs/sort'

module Dude
  module Dudes
    module Forks
      class Look
        def initialize(dude)
          @dude = dude
        end

        def call(id)
          color = Paint.job_of(@dude.id)&.dig(:color)
          Paint.new(id, color).call if color
          Dom::Jobs::Sort.new(@dude.dom).call if @dude.dom
        end
      end
    end
  end
end
