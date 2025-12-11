# frozen_string_literal: true

require_relative 'meta_manager/version'
require_relative 'meta_manager/config'
require_relative 'meta_manager/path_converter'
require_relative 'meta_manager/expander'
require_relative 'meta_manager/contractor'

module MetaManager
  class Error < StandardError; end
end
