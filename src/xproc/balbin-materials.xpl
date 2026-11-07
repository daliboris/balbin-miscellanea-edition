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
		<xhtml:section>
			<xhtml:h2></xhtml:h2>
			<xhtml:p></xhtml:p>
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
		
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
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
	<p:declare-step type="bcm:get-imaages-from-iiif">
		
		<p:documentation>
			<xhtml:section>
				<xhtml:h2></xhtml:h2>
				<xhtml:p></xhtml:p>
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
