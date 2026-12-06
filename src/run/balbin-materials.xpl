<p:declare-step 
	xmlns:p="http://www.w3.org/ns/xproc" 
	xmlns:xs="http://www.w3.org/2001/XMLSchema"
	xmlns:bcm="https://www.daliboris.cz/ns/xproc/balbin/materials"
	xmlns:dxfs="https://www.daliboris.cz/ns/xproc/file-system"
	xmlns:fs="https://www.daliboris.cz/ns/file-system"
	xmlns:xlog="https://www.daliboris.cz/ns/xproc/logging/1.0"
	xmlns:xhtml="http://www.w3.org/1999/xhtml"
	version="3.0">
	
	<p:import href="../includes/file-system-xpc-lib/src/xproc/file-system-xpc-lib.xpl" />
	<p:import href="../includes/log-xpc-lib/src/xproc/log-xpc-lib.xpl" />
	
	<p:documentation>
		<xhtml:section xml:lang="en">
			<xhtml:h1>Materials: page images</xhtml:h1>
			<xhtml:p>Steps for the page images of the printed edition. The pipeline renames the page images in a directory (<xhtml:code>bcm:rename-page-images</xhtml:code>); the directory and the shift of the page numbers are set in the call at the end of the pipeline. The steps <xhtml:code>bcm:get-iiif-manifest</xhtml:code> and <xhtml:code>bcm:get-images-from-iiif</xhtml:code> are not called.</xhtml:p>
		</xhtml:section>
		<xhtml:section xml:lang="cs">
			<xhtml:h1>Materiály: obrázky stran</xhtml:h1>
			<xhtml:p>Kroky pro obrázky stran tištěného vydání. Pipelina přejmenuje obrázky stran ve složce (<xhtml:code>bcm:rename-page-images</xhtml:code>); složka a posun čísel stran se nastavují ve volání na konci pipeliny. Kroky <xhtml:code>bcm:get-iiif-manifest</xhtml:code> a <xhtml:code>bcm:get-images-from-iiif</xhtml:code> se nevolají.</xhtml:p>
		</xhtml:section>
	</p:documentation>
   
	<!-- INPUT PORTS -->
  <p:input port="source" primary="true" sequence="true" />
  
   
	<!-- OUTPUT PORTS -->
	<p:output port="result" primary="true" />
	
	<!-- OPTIONS -->
	<p:option name="debug-path" select="()" as="xs:string?" />
	<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
	
	<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bcm:rename-page-images">

		<!-- TODO: the required option start-page is not used (only adding is passed to the stylesheet). Kept for now (2026-12-06). -->
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Rename the page images</xhtml:h2>
				<xhtml:p>Renames the page images in <xhtml:code>input-directory</xhtml:code>: the new names are computed by <xhtml:code>image-new-name.xsl</xhtml:code>, which shifts the page number in the file name by <xhtml:code>adding</xhtml:code> (<xhtml:code>dxfs:rename</xhtml:code>). Returns the list of the files with the old and new names.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Přejmenování obrázků stran</xhtml:h2>
				<xhtml:p>Přejmenuje obrázky stran ve složce <xhtml:code>input-directory</xhtml:code>: nové názvy vypočítá <xhtml:code>image-new-name.xsl</xhtml:code>, která posune číslo strany v názvu souboru o hodnotu <xhtml:code>adding</xhtml:code> (<xhtml:code>dxfs:rename</xhtml:code>). Na výstupu je seznam souborů se starými a novými názvy.</xhtml:p>
			</xhtml:section>
		</p:documentation>

		<!-- OUTPUT PORTS -->
		<p:output port="result" primary="true" />
		
		<!-- OPTIONS -->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		<p:option name="input-directory" as="xs:string" required="true" />		
		<p:option name="start-page" as="xs:integer" required="true" />		
		<p:option name="adding" as="xs:integer" required="true" />
		
		<!-- VARIABLES -->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
		<p:variable name="input-directory-uri" select="resolve-uri($input-directory, $base-uri)" />
		
		
		<p:directory-list path="{$input-directory-uri}" />
		<dxfs:file-details />
		<xlog:store output-directory="{$debug-path-uri}/rename-page-images" debug="{$debug}" file-name="directory-list.xml" step="1" />
	 
		<p:xslt>
	 	<p:with-input port="stylesheet" href="../xslt/materials/image-new-name.xsl" />
	 	<p:with-option name="parameters" select="map {'adding' : $adding }" />
	 </p:xslt>
		<xlog:store output-directory="{$debug-path-uri}/rename-page-images" debug="{$debug}" file-name="directory-list.xml" step="5" />
		
		<dxfs:rename />
		<xlog:store output-directory="{$debug-path-uri}/rename-page-images" debug="{$debug}" file-name="directory-list.xml" step="10" />
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bcm:get-iiif-manifest">
		
		<!-- TODO: not called anywhere. Kept for now (2026-12-06), together with bcm:get-images-from-iiif. -->
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Get a IIIF manifest</xhtml:h2>
				<xhtml:p>Downloads the IIIF manifest from <xhtml:code>manifest-url</xhtml:code> and returns it.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Získání manifestu IIIF</xhtml:h2>
				<xhtml:p>Stáhne manifest IIIF z adresy <xhtml:code>manifest-url</xhtml:code> a vrátí jej.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
		<p:input port="source" primary="true">
			<p:inline><empty /></p:inline>
		</p:input>
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		
		<p:option name="manifest-url" as="xs:anyURI" required="true"/>
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:http-request href="{$manifest-url}" />
		<p:identity />
		
	</p:declare-step>
	
	
<!-- 
		×××××××××××××××××××××××××××
		×××××  PIPELINE STEP  ×××××
		×××××××××××××××××××××××××××
	-->
	<p:declare-step type="bcm:get-images-from-iiif">
		
		<!-- TODO: unfinished stub, not called anywhere (renamed from the misspelled bcm:get-imaages-from-iiif, 2026-12-06). The page images are downloaded by balbin-facsimiles.xpl instead; implement or remove. -->
		<p:documentation>
			<xhtml:section xml:lang="en">
				<xhtml:h2>Get the images from IIIF</xhtml:h2>
				<xhtml:p>Not implemented: returns the source unchanged. Meant to download the page images listed in a IIIF manifest.</xhtml:p>
			</xhtml:section>
			<xhtml:section xml:lang="cs">
				<xhtml:h2>Získání obrázků z IIIF</xhtml:h2>
				<xhtml:p>Neimplementováno: vrátí vstup beze změny. Má stahovat obrázky stran uvedené v manifestu IIIF.</xhtml:p>
			</xhtml:section>
		</p:documentation>
		
		<!--
			>>>>>>>>>>>>>>>>>
			>> INPUT PORTS >>
			>>>>>>>>>>>>>>>>>
		-->
		<p:input port="source" primary="true" />
		
		<!--
			<<<<<<<<<<<<<<<<<<
			<< OUTPUT PORTS <<
			<<<<<<<<<<<<<<<<<<
		-->
		<p:output port="result" primary="true"  />
		
		<!--
			+++++++++++++
			++ OPTIONS ++
			+++++++++++++
		-->
		<p:option name="debug-path" select="()" as="xs:string?" />
		<p:option name="base-uri" as="xs:anyURI" select="static-base-uri()"/>
		
		<!--
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
			÷÷ VARIABLES ÷÷
			÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷
		-->
		<p:variable name="debug" select="$debug-path || '' ne ''" />
		<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
		
		<!--
			*******************
			** PIPELINE BODY **
			*******************
		-->
		<p:identity />
		
	</p:declare-step>
	
	
	<!-- VARIABLES -->
	<p:variable name="debug" select="$debug-path || '' ne ''" />
	<p:variable name="debug-path-uri" select="resolve-uri($debug-path, $base-uri)" />
	
	<!-- PIPELINE BODY -->
	<bcm:rename-page-images input-directory="../../../../images/misc.dec-2.lib-1" 
		debug-path="{$debug-path}" 
		start-page="6" adding="-5" />

</p:declare-step>
