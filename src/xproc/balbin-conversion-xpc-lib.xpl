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
  <xhtml:h1>Conversion of the translation</xhtml:h1>
  <xhtml:p>Steps converting the translation DOCX files to TEI (<xhtml:code>bcl:docx-to-xml</xhtml:code>, <xhtml:code>bcl:translation-xml-to-tei</xhtml:code>), merging the chapters into one document (<xhtml:code>bcl:merge-chapters</xhtml:code>) and deriving the other formats from it (<xhtml:code>bcl:change-format</xhtml:code>). Used by <xhtml:code>src/run/balbin-conversion.xpl</xhtml:code> and <xhtml:code>src/run/local.open-refine.xpl</xhtml:code> (local, not versioned).</xhtml:p>
 </xhtml:section>
 <xhtml:section xml:lang="cs">
  <xhtml:h1>Transformace překladu</xhtml:h1>
  <xhtml:p>Kroky, které převádějí soubory DOCX s překladem do TEI (<xhtml:code>bcl:docx-to-xml</xhtml:code>, <xhtml:code>bcl:translation-xml-to-tei</xhtml:code>), slučují kapitoly do jednoho dokumentu (<xhtml:code>bcl:merge-chapters</xhtml:code>) a odvozují z něj další formáty (<xhtml:code>bcl:change-format</xhtml:code>). Používají je <xhtml:code>src/run/balbin-conversion.xpl</xhtml:code> a <xhtml:code>src/run/local.open-refine.xpl</xhtml:code> (lokální, neverzovaná).</xhtml:p>
 </xhtml:section>
</p:documentation>
 
 <p:declare-step type="bcl:docx-to-xml">

   <p:documentation>
    <xhtml:section xml:lang="en">
     <xhtml:h2>DOCX to XML</xhtml:h2>
     <xhtml:p>Converts a DOCX document to simple XML with <xhtml:code>dxd:docx-to-xml</xhtml:code> (tracked changes accepted, direct formatting kept, markup cleaned), fixes the element names (<xhtml:code>xml-fix-element-names.xsl</xhtml:code>) and replaces the non-breaking spaces (<xhtml:code>xtxt:replace-non-break-space</xhtml:code>).</xhtml:p>
    </xhtml:section>
    <xhtml:section xml:lang="cs">
     <xhtml:h2>DOCX do XML</xhtml:h2>
     <xhtml:p>Převede dokument DOCX do jednoduchého XML pomocí <xhtml:code>dxd:docx-to-xml</xhtml:code> (revize přijaté, přímé formátování zachované, značkování vyčištěné), opraví názvy elementů (<xhtml:code>xml-fix-element-names.xsl</xhtml:code>) a nahradí nezlomitelné mezery (<xhtml:code>xtxt:replace-non-break-space</xhtml:code>).</xhtml:p>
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
   <p:with-input port="stylesheet" href="../xslt/conversion/xml-fix-element-names.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="5" />
  
  <xtxt:replace-non-break-space />
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="10" />
  
 </p:declare-step>
 
 <p:declare-step type="bcl:translation-xml-to-tei" name="translating-xml-to-tei">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>XML of the translation to TEI</xhtml:h2>
    <xhtml:p>Converts the XML of a translation DOCX to TEI. <xhtml:code>translation-xml-to-tei.xsl</xhtml:code> creates the TEI document (the header comes from <xhtml:code>src/data/miscellanea-decas-2.liber-1.xml</xhtml:code>); a chain of stylesheets in <xhtml:code>src/xslt/conversion/</xhtml:code> then refines it: line and page breaks, labels, marginal notes, bibliography, references to the facsimiles, headings, title page and front matter, names of persons and other entities, punctuation, additions, <xhtml:code>@xml:id</xhtml:code> and <xhtml:code>@xml:space</xhtml:code>.</xhtml:p>
    <xhtml:p>The order of the stylesheets matters. When <xhtml:code>debug-path</xhtml:code> is set, each stylesheet stores its result in <xhtml:code>translation-xml-to-tei</xhtml:code> of the debug directory, numbered by the step. The option <xhtml:code>starting-chapter</xhtml:code> is the number of the first chapter, used for the generated <xhtml:code>@xml:id</xhtml:code> values.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>XML překladu do TEI</xhtml:h2>
    <xhtml:p>Převede XML z dokumentu DOCX s překladem do TEI. <xhtml:code>translation-xml-to-tei.xsl</xhtml:code> vytvoří dokument TEI (hlavička pochází z <xhtml:code>src/data/miscellanea-decas-2.liber-1.xml</xhtml:code>); řetěz šablon ze složky <xhtml:code>src/xslt/conversion/</xhtml:code> jej pak upravuje: zalomení řádků a stran, návěští, marginální poznámky, bibliografie, odkazy na faksimile, nadpisy, titulní strana a úvodní část, jména osob a další entity, interpunkce, doplňky, <xhtml:code>@xml:id</xhtml:code> a <xhtml:code>@xml:space</xhtml:code>.</xhtml:p>
    <xhtml:p>Na pořadí šablon záleží. Je-li zadána volba <xhtml:code>debug-path</xhtml:code>, každá šablona uloží svůj výsledek do podsložky <xhtml:code>translation-xml-to-tei</xhtml:code> ladicí složky, očíslovaný podle kroku. Volba <xhtml:code>starting-chapter</xhtml:code> je číslo první kapitoly, z něhož se tvoří hodnoty <xhtml:code>@xml:id</xhtml:code>.</xhtml:p>
   </xhtml:section>
  </p:documentation>
  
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
   <p:with-input port="stylesheet" href="../xslt/conversion/translation-xml-to-tei.xsl" />
   <p:with-option name="parameters" select="map {'document-id' : 'miscellanea-decas-2.liber-1' }" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="1" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-lb.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="2" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-merge-following-seg.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="3" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-remove-empty-elements.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="4" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-fix-text.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="5" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-fix-hi.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="10" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="15" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="16" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-label-equal-sign.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="17" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-pb.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="18" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-change-marginal-note.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="19" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-bibl.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="20" />
  
  <!-- TODO: switched off; the stylesheet tei-add-bibl-ed.xsl does not exist in the repository (anymore).
       Kept for now (2026-12-06); remove the block, or restore the stylesheet, when it is clear whether
       editions of the cited works should be tagged. -->
  <!-- 
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-bibl-ed.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="25" />
  -->
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-whitespace.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="30" />
  

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-facs.xsl" />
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
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-group-heads.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="45" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-separate-titlePage.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="50" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-front.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="55" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-simplify-body.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="60" />

  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-names.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="65" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-split-persNames.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="70" />
  
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-dot.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="75" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-move-comma.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="80" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-fix-equal-sign-label.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="85" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-remove-empty-elements.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="90" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-merge-following-entities.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="95" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-identify-additions.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="100" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-add-xml-id.xsl" />
   <p:with-option name="parameters" select="map {
    'starting-chapter' : $starting-chapter 
    }" 
   />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="105" />
  
  <p:xslt>
   <p:with-input port="stylesheet" href="../xslt/conversion/tei-fix-xml-space.xsl" />
  </p:xslt>
  <xlog:store output-directory="{$debug-output-directory}" base-uri="{$base-uri}" file-name="{$file-stem}.xml" debug="{$debug}" step="110" />
  
  
 </p:declare-step>
 
 <p:declare-step type="bcl:merge-chapters" name="merging-chapters">
  
   <p:documentation>
    <xhtml:section xml:lang="en">
     <xhtml:h2>Merge the chapters</xhtml:h2>
     <xhtml:p>Merges the TEI documents of the chapters (sequence on the source port) into one document: the content of all <xhtml:code>tei:body</xhtml:code> elements goes into the body of the first document. Then it removes repeated page breaks (<xhtml:code>fix-multiple-pbs.xsl</xhtml:code>), adds <xhtml:code>tei:facsimile</xhtml:code> from the port <xhtml:code>facsimiles</xhtml:code> (<xhtml:code>tei-add-facsimile.xsl</xhtml:code>), sets <xhtml:code>@xml:id</xhtml:code> (option <xhtml:code>id</xhtml:code>) and adds the subtitle (option <xhtml:code>subtitle</xhtml:code>).</xhtml:p>
    </xhtml:section>
    <xhtml:section xml:lang="cs">
     <xhtml:h2>Sloučení kapitol</xhtml:h2>
     <xhtml:p>Sloučí dokumenty TEI jednotlivých kapitol (sekvence na vstupu) do jednoho dokumentu: obsah všech elementů <xhtml:code>tei:body</xhtml:code> vloží do těla prvního dokumentu. Potom odstraní opakovaná zalomení stran (<xhtml:code>fix-multiple-pbs.xsl</xhtml:code>), doplní <xhtml:code>tei:facsimile</xhtml:code> z portu <xhtml:code>facsimiles</xhtml:code> (<xhtml:code>tei-add-facsimile.xsl</xhtml:code>), nastaví <xhtml:code>@xml:id</xhtml:code> (volba <xhtml:code>id</xhtml:code>) a přidá podtitul (volba <xhtml:code>subtitle</xhtml:code>).</xhtml:p>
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
    <xhtml:h2>Derive the other formats</xhtml:h2>
    <xhtml:p>Derives the selected formats (<xhtml:code>target-format</xhtml:code>; empty = all) from the merged TEI and stores them in subdirectories of <xhtml:code>output-directory</xhtml:code> under the name <xhtml:code>file-name</xhtml:code>: <xhtml:code>jinn-tap</xhtml:code> (<xhtml:code>bcl:for-jinn-tap</xhtml:code>), <xhtml:code>annotation</xhtml:code> (<xhtml:code>bcl:for-annotation</xhtml:code>), <xhtml:code>open-refine</xhtml:code> (<xhtml:code>bcl:for-open-refine</xhtml:code>, plus the lists of entities by type in <xhtml:code>open-refine/{chapters}/*.txt</xhtml:code>) and <xhtml:code>text</xhtml:code> (plain text, <xhtml:code>bcl:for-plain-text</xhtml:code>; written when <xhtml:code>annotation</xhtml:code> is selected). The result port returns the document of the last derived format.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Odvození dalších formátů</xhtml:h2>
    <xhtml:p>Odvodí ze sloučeného TEI zvolené formáty (<xhtml:code>target-format</xhtml:code>; prázdná hodnota = všechny) a uloží je do podsložek složky <xhtml:code>output-directory</xhtml:code> pod názvem <xhtml:code>file-name</xhtml:code>: <xhtml:code>jinn-tap</xhtml:code> (<xhtml:code>bcl:for-jinn-tap</xhtml:code>), <xhtml:code>annotation</xhtml:code> (<xhtml:code>bcl:for-annotation</xhtml:code>), <xhtml:code>open-refine</xhtml:code> (<xhtml:code>bcl:for-open-refine</xhtml:code> a k tomu seznamy entit podle typu v <xhtml:code>open-refine/{chapters}/*.txt</xhtml:code>) a <xhtml:code>text</xhtml:code> (prostý text, <xhtml:code>bcl:for-plain-text</xhtml:code>; zapisuje se při volbě <xhtml:code>annotation</xhtml:code>). Na výstupu je dokument posledního odvozeného formátu.</xhtml:p>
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
  
  <!-- TODO: the plain text is written when 'annotation' is selected, although the option allows 'plain-text'
       (callers in this repository never pass 'plain-text'). Kept as it is (2026-12-06); decide whether the test
       should be $target-format = ('plain-text'). -->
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
    <xhtml:h2>TEI for JinnTap</xhtml:h2>
    <xhtml:p>Transforms the TEI for the editor JinnTap (<xhtml:code>tei-to-jinn-tap.xsl</xhtml:code>).</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>TEI pro JinnTap</xhtml:h2>
    <xhtml:p>Upraví TEI pro editor JinnTap (<xhtml:code>tei-to-jinn-tap.xsl</xhtml:code>).</xhtml:p>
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
   <p:with-input port="stylesheet" href="../xslt/export/tei-to-jinn-tap.xsl" />
  </p:xslt>
  
 </p:declare-step>
 
 <p:declare-step type="bcl:for-plain-text" name="for-plain-text" visibility="private">
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>Plain text</xhtml:h2>
    <xhtml:p>Transforms the TEI to plain text (<xhtml:code>tei-to-plain-text.xsl</xhtml:code>).</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Prostý text</xhtml:h2>
    <xhtml:p>Převede TEI na prostý text (<xhtml:code>tei-to-plain-text.xsl</xhtml:code>).</xhtml:p>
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
   <p:with-input port="stylesheet" href="../xslt/export/tei-to-plain-text.xsl" />
  </p:xslt>
  
 </p:declare-step>
 
 <p:declare-step type="bcl:for-annotation" name="for-annotation" visibility="private">
  
  <p:documentation>
   <xhtml:section xml:lang="en">
    <xhtml:h2>TEI for annotation</xhtml:h2>
    <xhtml:p>Returns the document unchanged; a placeholder for adjustments of the TEI for the annotation.</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>TEI pro anotaci</xhtml:h2>
    <xhtml:p>Vrátí dokument beze změny; místo pro budoucí úpravy TEI pro anotaci.</xhtml:p>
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
    <xhtml:h2>Data for OpenRefine</xhtml:h2>
    <xhtml:p>Makes the list of entities with their context in the text and links to the web application (<xhtml:code>tei-to-open-refine.xsl</xhtml:code>; options <xhtml:code>web-app-url</xhtml:code> and <xhtml:code>file-name</xhtml:code>, the name of the edition file in the application).</xhtml:p>
   </xhtml:section>
   <xhtml:section xml:lang="cs">
    <xhtml:h2>Data pro OpenRefine</xhtml:h2>
    <xhtml:p>Vytvoří seznam entit s jejich kontextem v textu a odkazy do webové aplikace (<xhtml:code>tei-to-open-refine.xsl</xhtml:code>; volby <xhtml:code>web-app-url</xhtml:code> a <xhtml:code>file-name</xhtml:code>, název souboru edice v aplikaci).</xhtml:p>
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
   <p:with-input port="stylesheet" href="../xslt/export/tei-to-open-refine.xsl" />
   <p:with-option name="parameters" select="map {
    'base-url' : $web-app-url,
    'file-name' : $file-name
    }" />
  
  </p:xslt>
 </p:declare-step>
  
</p:library>