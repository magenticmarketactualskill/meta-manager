# frozen_string_literal: true

require 'meta_manager'
require 'fileutils'
require 'tmpdir'

Before do
  @test_dir = Dir.mktmpdir
  @original_dir = Dir.pwd
  Dir.chdir(@test_dir)
end

After do
  Dir.chdir(@original_dir)
  FileUtils.rm_rf(@test_dir)
end
