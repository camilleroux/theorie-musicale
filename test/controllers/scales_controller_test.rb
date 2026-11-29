require 'test_helper'

class ScalesControllerTest < ActionDispatch::IntegrationTest
  test 'should get index' do
    get '/gammes'
    assert_response :success
  end

  test 'should show scale' do
    scale = Scale.first
    get "/gammes/#{scale.slug}"
    assert_response :success
    assert_select '.further-reading a[rel~=sponsored]'
  end

  test 'the pentatonic scale page presents the scale beyond its modes' do
    get '/gammes/pentatonique'
    assert_response :success
    assert_select 'title', 'Gamme pentatonique : notes, guitare et piano | Théorie musicale'
    assert_select 'meta[name=description][content^=?]', 'La gamme pentatonique en 5 notes'
    assert_select '#pentatonique-tonalites tbody tr', 12
    assert_select '#pentatonique-tonalites a[href=?]', '/gammes/pentatonique/modes/pentatonique-majeure'
    assert_select 'a[href=?]', '/gammes/blues'
    assert_select '#pentatonique-guitare'
  end

  test 'the pentatonic scale in a key keeps the generic page' do
    get '/tonalite/a/gammes/pentatonique'
    assert_response :success
    assert_select '#pentatonique-definition', 0
  end
end
