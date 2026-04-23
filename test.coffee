app=require './app.coffee'
assert=require 'assert'
tests=require 'gqtest'
gqdone=require 'gqdone'

it=tests.it
run=tests.doRun
log=console.log

id=null
_id=null
# dummy test for code integrity
it "should be able to run",(done)->
  done()

it "should be able to create entry",(done)->
  app.create "title","text for the entry",(e,r)->
    log r
    assert.equal r.title,"title"
    id=r.id
    _id=r._id
    done(e)

it "should be able to update entry",(done)->
  app.edit _id,"title2","text2 for the entry",(e,r)->
    assert.equal r,1
    done(e)

it "should be able to search entry",(done)->
  app.search "title2",(e,r)->
    log r
    assert.equal r.length>=1,true
    done(e)

it "should be able to remove entry",(done)->
  app.del _id,(e1,r)->
    log r
    assert.equal r>=1,true
    app.search "title2",(e2,r)->
      assert.equal r,0
      done(e1||e2)

run null,()->
  process.exit(0)