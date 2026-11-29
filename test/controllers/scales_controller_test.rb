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

  test 'the harmonic minor scale page presents the scale beyond its modes' do
    get '/gammes/mineure-harmonique'
    assert_response :success
    assert_select 'title', 'Gamme mineure harmonique : notes, modes et accords | Théorie musicale'
    assert_select 'meta[name=description][content^=?]', 'La gamme mineure harmonique : la mineure naturelle'
    assert_select '#mineure-harmonique-tonalites tbody tr', 12
    assert_select '#mineure-harmonique-tonalites a[href=?]', '/tonalite/d/gammes/mineure-harmonique/modes/mineure-harmonique', text: 'Ré mineur harmonique'
    assert_select '#mineure-harmonique-tonalites a[href=?]', '/gammes/mineure-harmonique/modes/mineure-harmonique'
    assert_select '#mineure-harmonique-tonalites a[href=?]', '/tonalite/cd/gammes/mineure-harmonique/modes/mineure-harmonique', text: 'Do dièse mineur harmonique'
    assert_select 'a[href=?]', '/gammes/mineure-melodique'
    assert_select '#harmonization'

    get '/tonalite/a/gammes/mineure-harmonique'
    assert_select '#mineure-harmonique-definition', 0
  end
end
