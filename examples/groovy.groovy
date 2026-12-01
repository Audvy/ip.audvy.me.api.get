import groovy.json.JsonSlurper

def info = new JsonSlurper().parse(URI.create('https://ip.audvy.me/api/json').toURL())

println "IP:       ${info.ip} (IPv${info.ipVersion})"
println "Location: ${info.location.city ?: 'unknown'}, ${info.location.country ?: 'unknown'}"
println "ISP:      ${info.network.isp ?: 'unknown'}"
