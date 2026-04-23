app=require "./app.coffee"
fs=require "fs"
path=require "path"

directoryPath = 'keepdata/';
fileList = fs.readdirSync directoryPath

fileList.forEach (file)->
  if path.extname(file)==".json"
    filePath=directoryPath+"/"+file
    try
      fileContent = fs.readFileSync(filePath, 'utf-8')
      data = JSON.parse(fileContent.trim())
      app.create data.title,data.textContent,(e,r)->
    catch err
      console.error "Error reading "+file,err

