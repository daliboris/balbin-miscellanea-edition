# XProc Analysis Report

## balbin-conversion-library.xpl
#### Documentation (0)
    
##### 

##### 

#### Namespaces (10)
    
| prefix | string |
| --- | --- |
| bcl | https://www.daliboris.cz/ns/xproc/balbin/conversion |
| dxd | https://www.daliboris.cz/ns/xproc/docx |
| dxfs | https://www.daliboris.cz/ns/xproc/file-system |
| fs | https://www.daliboris.cz/ns/file-system |
| p | http://www.w3.org/ns/xproc |
| tei | http://www.tei-c.org/ns/1.0 |
| xhtml | http://www.w3.org/1999/xhtml |
| xlog | https://www.daliboris.cz/ns/xproc/logging/1.0 |
| xs | http://www.w3.org/2001/XMLSchema |
| xml | http://www.w3.org/XML/1998/namespace |

#### Imports (0)
    

### Steps  (8 + 0)
      
#### Documentation (0)
    
##### 

##### 


#### **bcl:docx-to-xml**
#### Documentation (0)
    
##### 

##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 3)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | dxd:docx-to-xml |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | clean-markup | true | 
|   |   |   | debug-path | {$debug-path} | 
|   |   |   | keep-direct-formatting | true | 
|   |   |   | revisions | accept | 
| 3 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/xml-fix-element-names.xsl | 


#### **bcl:translation-xml-to-tei**
#### Documentation (0)
    
#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 58)
      
#### Documentation (0)
    


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/translation-xml-to-tei') | 
| 4 | dxfs:document-file-info | info |   |   | 
| 5 | p:variable | file-stem |   |   | 
|   |   |   | pipe | report@info | 
|   |   |   | select | /fs:file/@stem | 
| 6 | p:identity |  |   |   | 
| 7 | p:xslt |  |   |   | 
|   |   |   | parameters | map {'document-id' : 'miscellanea-decas-2.liber-1' } | 
|   |   |   | href | ../xslt/translation-xml-to-tei.xsl | 
| 8 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 1 | 
| 9 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-lb.xsl | 
| 10 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 2 | 
| 11 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-merge-following-seg.xsl | 
| 12 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 3 | 
| 13 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/../xslt/tei-remove-empty-elements.xsl | 
| 14 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 4 | 
| 15 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-fix-text.xsl | 
| 16 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 5 | 
| 17 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-fix-hi.xsl | 
| 18 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 10 | 
| 19 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-label.xsl | 
| 20 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 15 | 
| 21 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-label.xsl | 
| 22 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 16 | 
| 23 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-label-equal-sign.xsl | 
| 24 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 17 | 
| 25 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-pb.xsl | 
| 26 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 18 | 
| 27 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-change-marginal-note.xsl | 
| 28 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 19 | 
| 29 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-bibl.xsl | 
| 30 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 20 | 
| 31 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-whitespace.xsl | 
| 32 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 30 | 
| 33 | p:xslt |  |   |   | 
|   |   |   | parameters | map {     'pb-n-regex' : '^(\d+)(\*)?$',     'pb-n-suffix-regex' : '\*' ,     'page-file-suffix' : '-f' ,     'page-file-regex' : '^(.*pb)(\d{4})(-f)?(\.png)$' ,     'page-file-mask' : 'misc.dec-2.lib-1.pb____.png',     'page-placeholder' : '____'     } | 
|   |   |   | href | ../xslt/tei-add-facs.xsl | 
| 34 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 40 | 
| 35 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-group-heads.xsl | 
| 36 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 45 | 
| 37 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-separate-titlePage.xsl | 
| 38 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 50 | 
| 39 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-front.xsl | 
| 40 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 55 | 
| 41 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-simplify-body.xsl | 
| 42 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 60 | 
| 43 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-names.xsl | 
| 44 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 65 | 
| 45 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-split-persNames.xsl | 
| 46 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 70 | 
| 47 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-dot.xsl | 
| 48 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 75 | 
| 49 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-move-comma.xsl | 
| 50 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 80 | 
| 51 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-fix-equal-sign-label.xsl | 
| 52 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 85 | 
| 53 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-remove-empty-elements.xsl | 
| 54 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 90 | 
| 55 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-add-xml-id.xsl | 
| 56 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 95 | 
| 57 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-fix-xml-space.xsl | 
| 58 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$file-stem}.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 100 | 


#### **bcl:merge-chapters** (merging-chapters)
#### Documentation (0)
    
##### 

##### 

#### Options (4)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| id | name = id \| as = xs:string \| required = true |
| subtitle | name = subtitle \| as = xs:string \| required = true |

#### Ports (3)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| input | facsimiles | false |
| output | **result** | true |

### Steps  (0 + 16)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/merge-chapters') | 
| 4 | p:variable | base |   |   | 
|   |   |   | collection | true | 
|   |   |   | select | collection()[1] | 
| 5 | p:variable | facsimiles |   |   | 
|   |   |   | pipe | facsimiles@merging-chapters | 
|   |   |   | select | /tei:TEI/tei:facsimile | 
| 6 | p:wrap-sequence |  |   |   | 
|   |   |   | select | //tei:body/node() | 
|   |   |   | wrapper | tei:body | 
| 7 | p:identity | content |   |   | 
| 8 | p:replace |  |   |   | 
|   |   |   | match | tei:body | 
|   |   |   | pipe | result@content | 
|   |   |   | select | $base | 
| 9 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | merge-chapters.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 1 | 
| 10 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/merge/fix-multiple-pbs.xsl | 
| 11 | p:xslt |  |   |   | 
|   |   |   | parameters | map {     'image-directory-path' : '../../facsimiles/misc.dec-2.lib-1',     'facsimiles' : $facsimiles} | 
|   |   |   | href | ../xslt/merge/tei-add-facsimile.xsl | 
| 12 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | merge-chapters.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 5 | 
| 13 | p:add-attribute |  |   |   | 
|   |   |   | attribute-name | xml:id | 
|   |   |   | attribute-value | {$id} | 
| 14 | p:insert |  |   |   | 
|   |   |   | match | tei:titleStmt/tei:title[last()] | 
| 15 | p:namespace-delete |  |   |   | 
|   |   |   | prefixes | dxd xlog bcl xs fs dxfs xhtml | 
| 16 | xlog:store |  |   |   | 
|   |   |   | base-uri | {$base-uri} | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | merge-chapters.xml | 
|   |   |   | output-directory | {$debug-output-directory} | 
|   |   |   | step | 10 | 


#### **bcl:change-format** (changing-format)
#### Documentation (0)
    
##### 

##### 

#### Options (6)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:string? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| base-url | name = base-url \| as = xs:anyURI? \| select = () |
| output-directory | name = output-directory \| as = xs:string? \| select = () |
| file-name | name = file-name \| as = xs:string? \| select = () |
| target-format | name = target-format \| as = xs:string* \| values = ('tei-publisher', 'annotation', 'jinn-tap', 'open-refine', 'plain-text') \| select = () |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 7)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/change-format') | 
| 4 | p:if |  |   |   | 
|   |   |   | test | empty($target-format) or $target-format = ('jinn-tap') | 
| 5 | p:if |  |   |   | 
|   |   |   | test | empty($target-format) or $target-format = ('annotation') | 
| 6 | p:if |  |   |   | 
| 1 | p:for-each |  |   |   | 
| 1 | p:xslt |  |   |   | 
|   |   |   | parameters | map {'entity' : $type } | 
|   |   |   | pipe | result@items | 
|   |   |   | href | ../xslt/open-refine/tei-get-entity-list.xsl | 
|   |   |   | select | ('noble-houses', 'persons', 'places', 'organizations') | 
|   |   |   | test | empty($target-format) or $target-format = ('open-refine') | 
| 7 | p:if |  |   |   | 
|   |   |   | test | empty($target-format) or $target-format = ('annotation') | 


#### **bcl:for-jinn-tap** (for-jinn-tap)
#### Documentation (0)
    
##### 

##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:string? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 4)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/for-jinn-tap') | 
| 4 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-to-jinn-tap.xsl | 


#### **bcl:for-plain-text** (for-plain-text)
#### Documentation (0)
    
##### 

##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:string? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 4)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/for-jinn-tap') | 
| 4 | p:xslt |  |   |   | 
|   |   |   | href | ../xslt/tei-to-plain-text.xsl | 


#### **bcl:for-annotation** (for-annotation)
#### Documentation (0)
    
##### 

##### 

#### Options (3)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:string? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| output-directory | name = output-directory \| as = xs:string? \| select = () |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 1)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:identity |  |   |   | 


#### **bcl:for-open-refine** (for-open-refine)
#### Documentation (0)
    
##### 

##### 

#### Options (4)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:string? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| base-url | name = base-url \| as = xs:anyURI \| select = () |
| file-name | name = file-name \| as = xs:string \| select = () |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 4)
      
#### Documentation (0)
    
##### 

##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | debug-output-directory |   |   | 
|   |   |   | select | concat($debug-path, '/for-open-refine') | 
| 4 | p:xslt |  |   |   | 
|   |   |   | parameters | map {     'base-url' : $base-url,     'file-name' : $file-name     } | 
|   |   |   | href | ../xslt/tei-to-open-refine.xsl | 



## balbin-docx.xpl
#### **default**
#### Documentation (0)
    
##### 

#### Namespaces (9)
    
| prefix | string |
| --- | --- |
| c | http://www.w3.org/ns/xproc-step |
| dxd | https://www.daliboris.cz/ns/xproc/docx |
| dxfs | https://www.daliboris.cz/ns/xproc/file-system |
| p | http://www.w3.org/ns/xproc |
| xf | https://www.example.com/ns/xproc/function |
| xhtml | http://www.w3.org/1999/xhtml |
| xmt | https://www.example.com/ns/xproc/metodology |
| xs | http://www.w3.org/2001/XMLSchema |
| xml | http://www.w3.org/XML/1998/namespace |

#### Imports (2)
    
- ../includes/docx-xpc-lib/src/xproc/docx-xpc-lib.xpl
- ../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl

#### Options (4)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| output-directory | name = output-directory \| as = xs:string \| select = '../../../_/output/docx' |
| input-directory | name = input-directory \| as = xs:string \| select = '../../../text/input/docx' |

#### Ports (1)
    
| direction | value | primary |
| --- | --- | ---| 
| output | **result** | true |

### Steps  (1 + 2)
      


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | input-directory-uri |   |   | 
|   |   |   | select | resolve-uri($input-directory, $base-uri) | 
| 2 | p:group |  |   |   | 
| 1 | p:for-each |  |   |   | 
|   |   |   | select | //c:file | 
|   |   |   | use-when | true() | 

#### **xmt:process-docx** (processing-docx)
#### Options (3)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| output-directory | name = output-directory \| as = xs:string |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 7)
      


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:identity | items |   |   | 
| 2 | p:for-each |  |   |   | 
|   |   |   | select | //document/item | 
|   |   |   | pipe | result@items | 
| 3 | p:for-each |  |   |   | 
|   |   |   | select | //relations/item | 
|   |   |   | pipe | result@items | 
| 4 | dxd:docx-to-xml |  |   |   | 
|   |   |   | keep-direct-formatting | true | 
|   |   |   | pipe | source@processing-docx | 
| 5 | p:store |  |   |   | 
|   |   |   | href | {$output-directory}/xml/xml-dirrect-formatting.xml | 
| 6 | dxd:docx-to-xml |  |   |   | 
|   |   |   | clean-markup | true | 
|   |   |   | keep-direct-formatting | true | 
|   |   |   | pipe | source@processing-docx | 
| 7 | p:store |  |   |   | 
|   |   |   | href | {$output-directory}/xml/xml-dirrect-formatting-clean-markup.xml | 



## balbin-materials.xpl
#### **default**
#### Documentation (0)
    
##### 

#### Namespaces (8)
    
| prefix | string |
| --- | --- |
| bcm | https://www.daliboris.cz/ns/xproc/balbin/materials |
| dxfs | https://www.daliboris.cz/ns/xproc/file-system |
| fs | https://www.daliboris.cz/ns/file-system |
| p | http://www.w3.org/ns/xproc |
| xhtml | http://www.w3.org/1999/xhtml |
| xlog | https://www.daliboris.cz/ns/xproc/logging/1.0 |
| xs | http://www.w3.org/2001/XMLSchema |
| xml | http://www.w3.org/XML/1998/namespace |

#### Imports (2)
    
- ../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl
- ../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (3 + 3)
      


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | bcm:rename-page-images |  |   |   | 
|   |   |   | adding | -5 | 
|   |   |   | debug-path | {$debug-path} | 
|   |   |   | input-directory | ../../../../images/misc.dec-2.lib-1 | 
|   |   |   | start-page | 6 | 

#### **bcm:rename-page-images**
#### Options (5)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| input-directory | name = input-directory \| as = xs:string \| required = true |
| start-page | name = start-page \| as = xs:integer \| required = true |
| adding | name = adding \| as = xs:integer \| required = true |

#### Ports (1)
    
| direction | value | primary |
| --- | --- | ---| 
| output | **result** | true |

### Steps  (0 + 10)
      


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:variable | input-directory-uri |   |   | 
|   |   |   | select | resolve-uri($input-directory, $base-uri) | 
| 4 | p:directory-list |  |   |   | 
|   |   |   | path | {$input-directory-uri} | 
| 5 | dxfs:file-details |  |   |   | 
| 6 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-page-images | 
|   |   |   | step | 1 | 
| 7 | p:xslt |  |   |   | 
|   |   |   | parameters | map {'adding' : $adding } | 
|   |   |   | href | ../xslt/materials/image-new-name.xsl | 
| 8 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-page-images | 
|   |   |   | step | 5 | 
| 9 | dxfs:rename |  |   |   | 
| 10 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-page-images | 
|   |   |   | step | 10 | 


#### **bcm:get-iiif-manifest**
#### Documentation (0)
    
##### 

#### Options (3)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| manifest-url | name = manifest-url \| as = xs:anyURI \| required = true |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 4)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:http-request |  |   |   | 
|   |   |   | href | {$manifest-url} | 
| 4 | p:identity |  |   |   | 


#### **bcm:get-imaages-from-iiif**
#### Documentation (0)
    
##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 3)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | resolve-uri($debug-path, $base-uri) | 
| 3 | p:identity |  |   |   | 



## balbin-resources-xpc-lib.xpl
#### Documentation (0)
    
##### 

#### Namespaces (10)
    
| prefix | string |
| --- | --- |
| br | https://www.daliboris.cz/ns/xproc/balbin/resources |
| c | http://www.w3.org/ns/xproc-step |
| dxfs | https://www.daliboris.cz/ns/xproc/file-system |
| fs | https://www.daliboris.cz/ns/file-system |
| p | http://www.w3.org/ns/xproc |
| tei | http://www.tei-c.org/ns/1.0 |
| xhtml | http://www.w3.org/1999/xhtml |
| xlog | https://www.daliboris.cz/ns/xproc/logging/1.0 |
| xs | http://www.w3.org/2001/XMLSchema |
| xml | http://www.w3.org/XML/1998/namespace |

#### Imports (0)
    

### Steps  (5 + 0)
      
#### Documentation (0)
    
##### 


#### **br:rename-files** (renaming-files)
#### Documentation (0)
    
##### 

#### Options (3)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| as = xs:anyURI? \| select = () |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| input-directory | name = input-directory \| as = xs:anyURI \| required = true |

#### Ports (1)
    
| direction | value | primary |
| --- | --- | ---| 
| output | **result** | true |

### Steps  (0 + 10)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | as | xs:boolean | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | as | xs:anyURI? | 
|   |   |   | select | if(empty($debug-path))     then ()     else p:urify($debug-path, $base-uri) | 
| 3 | p:variable | input-directory-uri |   |   | 
|   |   |   | select | p:urify($input-directory, $base-uri) | 
| 4 | p:directory-list |  |   |   | 
|   |   |   | path | {$input-directory-uri} | 
| 5 | dxfs:file-details |  |   |   | 
| 6 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-files | 
|   |   |   | step | 1 | 
| 7 | p:viewport |  |   |   | 
|   |   |   | match | c:file | 
| 8 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-files | 
|   |   |   | step | 5 | 
| 9 | dxfs:rename |  |   |   | 
| 10 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | directory-list.xml | 
|   |   |   | output-directory | {$debug-path-uri}/rename-page-images | 
|   |   |   | step | 10 | 


#### **br:convert-to-tei** (convertin-to-tei)
#### Documentation (0)
    
##### 

#### Options (4)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| input-directory | name = input-directory \| as = xs:anyURI \| required = true |
| output-directory | name = output-directory \| as = xs:anyURI \| required = true |

#### Ports (1)
    
| direction | value | primary |
| --- | --- | ---| 
| output | **result** | true |

### Steps  (0 + 8)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | as | xs:boolean | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | as | xs:anyURI? | 
|   |   |   | select | if(empty($debug-path))     then ()     else p:urify($debug-path, $base-uri) | 
| 3 | p:variable | input-directory-uri |   |   | 
|   |   |   | select | p:urify($input-directory, $base-uri) | 
| 4 | p:variable | output-directory-uri |   |   | 
|   |   |   | select | p:urify($output-directory, $base-uri) | 
| 5 | p:variable | name-to-entity |   |   | 
|   |   |   | select | map {    'osoby' : 'person',     'mista' : 'place' ,     'rody' : 'noble-house' } | 
| 6 | p:directory-list |  |   |   | 
|   |   |   | path | {$input-directory-uri} | 
| 7 | dxfs:file-details |  |   |   | 
| 8 | p:for-each |  |   |   | 
| 1 | p:xslt |  |   |   | 
|   |   |   | parameters | map {      'csv-uri' : $full-path,       'item-name' :  $name-to-entity?($name) } | 
|   |   |   | href | ../xslt/resources/tsv-to-xml.xsl | 
|   |   |   | select | //c:file | 


#### **br:enrich-wikidata** (enriching-wikidata)
#### Documentation (0)
    
##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 3)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | as | xs:boolean | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | as | xs:anyURI? | 
|   |   |   | select | if(empty($debug-path))     then ()     else p:urify($debug-path, $base-uri) | 
| 3 | p:viewport |  |   |   | 
|   |   |   | match | tei:idno[@Wikidata] | 


#### **br:get-wikidata** (getting-wikidata)
#### Documentation (0)
    
##### 

#### Options (2)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 7)
      
#### Documentation (0)
    
##### 



| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | as | xs:boolean | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | as | xs:anyURI? | 
|   |   |   | select | if(empty($debug-path))     then ()     else p:urify($debug-path, $base-uri) | 
| 3 | p:variable | url-template |   |   | 
|   |   |   | select | 'https://www.wikidata.org/w/rest.php/wikibase/v1/entities/items/[[id]]' | 
| 4 | p:variable | id |   |   | 
|   |   |   | select | /*/normalize-space() | 
| 5 | p:variable | url |   |   | 
|   |   |   | select | replace($url-template, '\[\[.*[^\]]\]\]', $id) | 
| 6 | p:http-request |  |   |   | 
|   |   |   | href | {$url} | 
| 7 | xlog:store |  |   |   | 
|   |   |   | debug | {$debug} | 
|   |   |   | file-name | {$id}.json | 
|   |   |   | output-directory | {$debug-path-uri}/get-wikidata | 
|   |   |   | step | 1 | 


#### **br:download-facsimiles** (downloading-facsimiles)
#### Documentation (84)
    
##### 

##### Stažení faksimilí
Stáhne digitální kopie obrázků z on-line zdroje do lokální složky.
#### Options (3)
      
| name | properties |
| --- | --- |
| debug-path | name = debug-path \| select = () \| as = xs:string? |
| base-uri | name = base-uri \| as = xs:anyURI \| select = static-base-uri() |
| output-directory | name = output-directory \| as = xs:anyURI? \| select = () |

#### Ports (2)
    
| direction | value | primary |
| --- | --- | ---| 
| input | **source** | true |
| output | **result** | true |

### Steps  (0 + 5)
      
#### Documentation (84)
    
##### 

##### Stažení faksimilí
Stáhne digitální kopie obrázků z on-line zdroje do lokální složky.


| position | step | name | parameter | value | 
| --- | --- | --- | --- | --- | 
| 1 | p:variable | debug |   |   | 
|   |   |   | select | $debug-path \|\| '' ne '' | 
| 2 | p:variable | debug-path-uri |   |   | 
|   |   |   | select | p:urify($debug-path, $base-uri) | 
| 3 | p:for-each |  |   |   | 
|   |   |   | select | //tei:graphic[@source] | 
| 4 | p:count |  |   |   | 
| 5 | p:identity |  |   |   | 



