<p:library  xmlns:p="http://www.w3.org/ns/xproc" 
 xmlns:xs="http://www.w3.org/2001/XMLSchema" 
 xmlns:bcl="https://www.daliboris.cz/ns/xproc/balbin/conversion"
 xmlns:dxd="https://www.daliboris.cz/ns/xproc/docx"
 xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
 xmlns:xtxt="https://www.daliboris.cz/ns/xproc/text/1.0"
 xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
 xmlns:fs="https://www.daliboris.cz/ns/file-system"
 xmlns:tei = "http://www.tei-c.org/ns/1.0" 
 xmlns:xhtml="http://www.w3.org/1999/xhtml"
 version="3.0">

 <p:import href="../includes/docx-xpc-lib/src/xproc/docx-xpc-lib.xpl" />
 <p:import href="../includes/text-xpc-lib/src/xproc/text-xpc-lib.xpl" />
 <p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
 <p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />

<p:documentation>
 <xhtml:section xml:lang="en">
  <xhtml:h1></xhtml:h1>
  <xhtml:p></xhtml:p>
 </xhtml:section>
 <xhtml:section xml:lang="cs">
  <xhtml:h1></xhtml:h1>
  <xhtml:p></xhtml:p>
 </xhtml:section>
</p:documentation>
 
 <p:declare-step type="bcl:docx-to-xml">

   <p:documentation>
    <xhtml:section xml:lang="en">
     <xhtml:h2></xhtml:h2>
     <xhtml:p></xhtml:p>
    </xhtml:section>
    <xhtml:section xml:lang="cs">
     <xhtml:h2></xhtml:h2>
     <xhtml:p></xhtml:p>
    </xhtml:section>
   </p:documentation>
  
  <p:input  port="source" primary="true"/>
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/docx-to-xml')" />
  
  <dxfs:document-file-info name="info" />
  <p:variable name="file-stem" select="/fs:file/@stem" pipe="report@info" />
  
  <dxd:docx-to-xml revisions="accept" keep-direct-formatting="true" clean-markup="true" debug-path="{$debug-path}" base-uri="{$base-uri}"/>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="1" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/xml-fix-element-names.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="5" />
  
  <xtxt:replace-non-break-space />
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="10" />
  
 </p:declare-step>
 
 <p:declare-step type="bcl:translation-xml-to-tei" name="translating-xml-to-tei">
  <p:documentation></p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true"/>
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <p:option name="starting-chapter" as="xs:integer" select="0" />
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/translation-xml-to-tei')" />
  
  <dxfs:document-file-info name="info" />
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="document-file-info.xml" debug="{$debug}" step="0">
   <p:with-input port="source" pipe="report@info" />
  </xlog:store>
  <p:variable name="file-stem" select="if(/fs:file/@parent-directory-name = 'Temp') 
   then tokenize($debug-path, '/')[.][last()] 
   else /fs:file/@stem" pipe="report@info" />
  
  <p:identity message="debug-path: {$debug-path}" />
  <p:identity message="debug-output-directory: {$debug-output-directory}" />
  <p:identity message="file-stem: {$file-stem}" />
  
  <p:identity>
   <p:with-input pipe="source@translating-xml-to-tei" />
  </p:identity>
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/translation-xml-to-tei.xsl" />
   <p:with-option name="parameters" select="map {'document-id' : 'miscellanea-decas-2.liber-1' }" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="1" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-lb.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="2" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-merge-following-seg.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="3" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/../xslt/tei-remove-empty-elements.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="4" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-fix-text.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="5" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-fix-hi.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="10" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="15" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="16" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-label-equal-sign.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="17" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-pb.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="18" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-change-marginal-note.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="19" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-bibl.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="20" />
  
  <!-- 
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-bibl-ed.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="25" />
  -->
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-whitespace.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="30" />
  

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-facs.xsl" />
   <p:with-option name="parameters" select="map {
    'pb-n-regex' : '^(\d+)(\*)?$',
    'pb-n-suffix-regex' : '\*' ,
    'page-file-suffix' : '-f' ,
    'page-file-regex' : '^(.*pb)(\d{4})(-f)?(\.png)$' ,
    'page-file-mask' : 'misc.dec-2.lib-1.pb____.png',
    'page-placeholder' : '____'
    }" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="40" />
  
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-group-heads.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="45" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-separate-titlePage.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="50" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-front.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="55" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-simplify-body.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="60" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-names.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="65" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-split-persNames.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="70" />
  
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-dot.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="75" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-move-comma.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="80" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-fix-equal-sign-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="85" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-remove-empty-elements.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="90" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-merge-following-entities.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="95" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-identify-additions.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="100" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-add-xml-id.xsl" />
   <p:with-option name="parameters" select="map {
    'starting-chapter' : $starting-chapter 
    }" 
   />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="105" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-fix-xml-space.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="110" />
  
  
 </p:declare-step>
 
 <p:declare-step type="bcl:merge-chapters" name="merging-chapters">
  
   <p:documentation>
    <xhtml:section xml:lang="en">
     <xhtml:h2></xhtml:h2>
     <xhtml:p></xhtml:p>
    </xhtml:section>
    <xhtml:section xml:lang="cs">
     <xhtml:h2></xhtml:h2>
     <xhtml:p></xhtml:p>
    </xhtml:section>
   </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" sequence="true"/>
  <p:input port="facsimiles" primary="false" sequence="false" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" select="()" as="xs:string?" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <p:option name="id" as="xs:string" required="true" />		
  <p:option name="subtitle" as="xs:string" required="true" />		
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/merge-chapters')" />
  
  <p:variable name="base" collection="true" select="collection()[1]" />
  <p:variable name="facsimiles" select="/tei:TEI/tei:facsimile" pipe="facsimiles@merging-chapters" />

 <p:wrap-sequence wrapper="tei:body">
  <p:with-input select="//tei:body/node()" />
 </p:wrap-sequence>
  
  <!--<p:wrap match="tei:body" wrapper="tei:text" />-->
  <p:identity name="content"/>

  
  <p:replace match="tei:body">
   <p:with-input port="source" select="$base" />
   <p:with-input port="replacement" pipe="result@content" />
  </p:replace>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="merge-chapters.xml" debug="{$debug}" step="1" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/merge/fix-multiple-pbs.xsl" />
  </p:xslt>
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/merge/tei-add-facsimile.xsl" />
   <p:with-option name="parameters" select="map {
    'image-directory-path' : '../../facsimiles/misc.dec-2.lib-1',
    'facsimiles' : $facsimiles}" /> <!-- '../../../../facsimiles/misc.dec-2.lib-1' -->
   
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="merge-chapters.xml" debug="{$debug}" step="5" />
  
  <p:add-attribute attribute-name="xml:id" attribute-value="{$id}" />
  <p:insert match="tei:titleStmt/tei:title[last()]">
   <p:with-input port="insertion">
    <p:inline><tei:title type="sub">{$subtitle}</tei:title> </p:inline>
   </p:with-input>
  </p:insert>
  
  <p:namespace-delete prefixes="dxd xlog bcl xs fs dxfs xhtml" />
  
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="merge-chapters.xml" debug="{$debug}" step="10" />
  
 </p:declare-step>
 
 <!-- 
      **************
      ***  STEP  ***
      **************
 -->
 <p:declare-step type="bcl:change-format" name="changing-format">
  
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" as="xs:string?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <p:option name="web-app-url" as="xs:anyURI?" select="()"/>
  <p:option name="output-directory" as="xs:string?" select="()" />
  <p:option name="file-name" as="xs:string?" select="()" />
  <p:option name="id" as="xs:string?" select="()" />
  <p:option name="chapters" as="xs:string?" select="()" />
  <p:option name="target-format" as="xs:string*"  
    values="('tei-publisher', 'annotation', 'jinn-tap', 'open-refine', 'plain-text')" 
    select="()"/>
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/change-format')" />
  
  <p:if test="empty($target-format) or $target-format = ('jinn-tap')">
   <bcl:for-jinn-tap>
    <p:with-input port="source" pipe="source@changing-format" />
   </bcl:for-jinn-tap>
   <p:if test="exists($file-name) and exists($output-directory)">
    <xlog:store output-directory="{$output-directory}/jinn-tap" base-uri="{$base-uri}" file-name="{$file-name}" debug="{exists($output-directory)}"/>    
   </p:if>
  </p:if>

  <p:if test="empty($target-format) or $target-format = ('annotation')">
   <bcl:for-annotation>
    <p:with-input port="source" pipe="source@changing-format" />
   </bcl:for-annotation>
   <p:if test="exists($file-name) and exists($output-directory)">
    <xlog:store output-directory="{$output-directory}/annotation" base-uri="{$base-uri}" file-name="{$file-name}" debug="{exists($output-directory)}"/>
   </p:if>
  </p:if>
  
  <p:if test="empty($target-format) or $target-format = ('open-refine')">
   <bcl:for-open-refine web-app-url="{$web-app-url}" file-name="{$file-name}">
    <p:with-input port="source" pipe="source@changing-format" />
   </bcl:for-open-refine>
   <p:identity name="items" />

   <xlog:store output-directory="{$output-directory}/open-refine" base-uri="{$base-uri}" file-name="{$file-name}" debug="{exists($output-directory)}"/>
   
   <p:for-each>
    <p:with-input select="('noble-houses', 'persons', 'places', 'organizations')"/>
    <p:variable name="type" select="." />
    <p:xslt>
     <p:with-input port="source" pipe="result@items" />
     <p:with-input port="stylesheet" href="../xslt/open-refine/tei-get-entity-list.xsl" />
     <p:with-option name="parameters" select="map {'entity' : $type }" />
    </p:xslt>
    <xlog:store output-directory="{$output-directory}/open-refine/{$chapters}" base-uri="{$base-uri}" file-name="{$type}.txt" debug="{exists($output-directory)}"/>
   </p:for-each>
   <p:identity>
    <p:with-input pipe="result@items" />
   </p:identity>
  </p:if>
  
  <p:if test="empty($target-format) or $target-format = ('annotation')">
   <bcl:for-plain-text>
    <p:with-input port="source" pipe="source@changing-format" />
   </bcl:for-plain-text>
   <p:if test="exists($file-name) and exists($output-directory)">
    <xlog:store output-directory="{$output-directory}/text" base-uri="{$base-uri}" file-name="{$file-name}" debug="{exists($output-directory)}"/>
   </p:if>
  </p:if>

 </p:declare-step>
 
 <p:declare-step type="bcl:for-jinn-tap" name="for-jinn-tap" visibility="private">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" as="xs:string?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/for-jinn-tap')" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-to-jinn-tap.xsl" />
  </p:xslt>
  
 </p:declare-step>
 
 <p:declare-step type="bcl:for-plain-text" name="for-plain-text" visibility="private">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" as="xs:string?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/for-jinn-tap')" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-to-plain-text.xsl" />
  </p:xslt>
  
 </p:declare-step>
 
 <p:declare-step type="bcl:for-annotation" name="for-annotation" visibility="private">
  
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" as="xs:string?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  <p:option name="output-directory" as="xs:string?" select="()" />
  
  <p:identity />
  
 </p:declare-step>
  
 <p:declare-step type="bcl:for-open-refine" name="for-open-refine" visibility="private">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2></xhtml:h2>
    <xhtml:p></xhtml:p>
   </xhtml:section>
  </p:documentation>
  
  <!-- INTPUT PORTS -->
  <p:input  port="source" primary="true" />
  
  <!-- OUTPUT PORTS -->
  <p:output port="result" primary="true" />
  
  <!-- OPTIONS -->
  <p:option name="debug-path" as="xs:string?" select="()" />
  <p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
  <p:option name="web-app-url" as="xs:anyURI" select="()"/>
  <p:option name="file-name" as="xs:string" select="()"/>
  
  <!-- VARIABLES -->
  <p:variable name="debug" select="$debug-path || '' ne ''" />
  <p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
  <p:variable name="debug-output-directory" select="concat($debug-path, '/for-open-refine')" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/tei-to-open-refine.xsl" />
   <p:with-option name="parameters" select="map {
    'base-url' : $web-app-url,
    'file-name' : $file-name
    }" />
  
  </p:xslt>
 </p:declare-step>
  
</p:library>