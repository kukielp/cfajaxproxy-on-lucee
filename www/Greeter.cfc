component {

    // Remote method the cfajaxproxy-generated JS class will call.
    remote string function hello( required string name ) returnformat="plain" {
        return "Hello, " & arguments.name & "! — answered by Lucee " & server.lucee.version
             & " at " & timeFormat( now(), "HH:mm:ss" );
    }

}
