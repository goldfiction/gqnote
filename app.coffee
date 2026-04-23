log=console.log

Datastore = require 'nedb'
db = new Datastore({ filename: './database/nedb.json', autoload: true });
db.persistence.compactDatafile()
db.persistence.setAutocompactionInterval(120000)
log "nedb loaded..."

noteSchema=()->
  @id=0
  @title=""
  @textContent=""
  @textContentHtml=""
  @createdTimestampUsec=0
  @userEditedTimestampUsec=0
  @color="DEFAULT"
  @isTrashed=false
  @isPinned=false
  @isArchived=false

db.getNextId = (counterName, callback)->
  this.update { _id: counterName },{ $inc: { seq: 1 } },{ upsert: true, returnUpdatedDocs: true },(err, affected, counter)->
    callback(err, counter.seq)

create=(title,text,cb)->
  db.getNextId "noteID",(e,nextID)->
    note=new noteSchema()
    note.id=nextID
    note.title=title
    note.textContent=text
    note.textContentHtml=text
    note.createdTimestampUsec=Date.now()
    note.userEditedTimestampUsec=Date.now()
    log note
    db.insert note,(err, newDoc)->
      if err
        log err
      log('Inserted '+newDoc.title+' with ID '+newDoc._id)
      log newDoc
      db.ensureIndex { fieldName: "id", unique: true },(err2)->
        cb(err||err2,newDoc)

edit=(_id,title,text,cb)->
  db.update { _id: _id},{ $set: { title: title, textContent: text, textContentHtml:text,userEditedTimestampUsec:Date.now()} }, { upsert: true },(err, numReplaced)->
    log("replaced---->" + numReplaced)
    db.loadDatabase()
    cb err,numReplaced

del=(_id,cb)->
  db.update { _id: _id},{ $set: { userEditedTimestampUsec:Date.now(), isTrashed:true} },{},(err, numReplaced)->
    log("replaced---->" + numReplaced)
    db.loadDatabase()
    cb err,numReplaced  

search=(str,cb)->
  regex=new RegExp str.toLowerCase(),'i'
  db.find {$and:[{$or:[{title:{$regex:regex}},{textContent:{$regex:regex}}]},{isTrashed:false},{isArchived:false}]},(e,docs)->
    for doc in docs
      log doc.title+" ["+doc._id+"] ->"
      log doc.textContent
    cb e,docs
  
importData=()->
  

exportData=()->
  db.find {},(e,docs)->
    for doc in docs
      log doc.title+" ["+doc._id+"] ->"
      log doc.textContent
    cb e,docs

exports.create=create
exports.edit=edit
exports.del=del
exports.search=search
exports.importData=importData
exports.exportData=exportData