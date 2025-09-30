require "test_helper"

class BalloonsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get balloons_index_url
    assert_response :success
  end
end
