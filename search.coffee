app=require "./app.coffee"
#console.log process.argv[2]
app.search process.argv[2],(e,r)->
  