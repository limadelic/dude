require_relative '../paint'
require_relative '../../dom/sort'

module Dude
  module Dudes
    module Forks
      class Place
        def initialize(id, dude)
          @id = id
          @dude = dude
        end

        def call
          color = Paint.job_of(@dude.id)&.dig(:color)
          Paint.new(@id, color).call if color
          Dom::Sort.new(@dude.dom).call if @dude.dom
        end
      end
    end
  end
end
