<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  xmlns:xs="http://www.w3.org/2001/XMLSchema"
  xmlns:xd="http://www.oxygenxml.com/ns/doc/xsl"
  xmlns:xbf="https://www.daliboris.cz/ns/xslt/balbin/functions"
  xmlns="http://www.tei-c.org/ns/1.0"
  exclude-result-prefixes="#all"
  version="3.0">
  <xd:doc scope="stylesheet">
    <xd:desc>
      <xd:p><xd:b>Created on:</xd:b> Nov 11, 2025</xd:p>
      <xd:p><xd:b>Author:</xd:b> Boris</xd:p>
      <xd:p></xd:p>
    </xd:desc>
  </xd:doc>
  
  <xsl:param name="csv-uri" as="xs:string" select="'../../../../resources/data-to-import/2025-11-10/osoby-1-200.tsv'"  use-when="false()" />
  <xsl:param name="csv-uri" as="xs:string" select="'../../../../resources/data-to-import/2025-11-10/rody.tsv'"   />
  <xsl:param name="csv-encoding" as="xs:string" select="'UTF-8'" />
  <xsl:param name="item-name" static="true" select="'person'" use-when="false()" />
  <xsl:param name="item-name" select="'noble-house'" />

  
  <xsl:output indent="yes" />
  
  <xsl:template name="xsl:initial-template">
    
    <xsl:choose>
      <xsl:when test="unparsed-text-available($csv-uri, $csv-encoding)">
        <xsl:variable name="csv" select="unparsed-text($csv-uri, $csv-encoding)"/>
        <xsl:variable name="lines" select="tokenize($csv, '[\r|\n]')[.]"/>
        <xsl:for-each select="tail($lines)"> <!-- skip head -->
          <xsl:variable name="items" select="tokenize(., '[\t]')"/>
          <xsl:message> {$item-name} .... {count($items)} </xsl:message>
          <xsl:choose>
            <xsl:when test="$item-name = 'person'">
              <xsl:call-template name="person">
                <xsl:with-param name="items" select="$items" tunnel="true" />
              </xsl:call-template>
            </xsl:when>
            
            <xsl:when test="$item-name = 'noble-house'">
              <xsl:call-template name="noble-house">
                <xsl:with-param name="items" select="$items" tunnel="true" />
              </xsl:call-template>
            </xsl:when>
            
            <xsl:when test="$item-name = 'place'">
              <xsl:call-template name="place">
                <xsl:with-param name="items" select="$items" tunnel="true" />
              </xsl:call-template>
            </xsl:when>
            
            
          </xsl:choose>
        </xsl:for-each>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  
  <!--
    <person xml:id="z-Rozumberka-Petr-Vok">
               <persName>
                  <forename>Petr Vok</forename>
                  <nameLink>z</nameLink>
                  <placeName>Rožumberka</placeName>
               </persName>
               <birth>1539</birth>
               <death>1611</death>
               <persName>
                  <name>Petrus Wok de Rosenberg</name>
               </persName>
               <idno type="NK-AUT">jn20000728571</idno>
               <idno type="NK-AUT-SYS">000071753</idno>
               <persName source="nk-aut:1001.a">
                  <name>z Rožmberka, Petr Vok</name>
               </persName>
               <persName source="nk-aut:4000.a">
                  <name>Petr Vok z Rožmberka</name>
               </persName>
               <birth source="nk-aut:1001.d">1539</birth>
               <death source="nk-aut:1001.d">1611</death>
               <note source="nk-aut:6780"><p>Narozen 1.10.1539 v Českém Krumlově, zemřel 6.11.1611 v Třeboni. Šlechtic, poslední z Rožmberků.</p></note>
               <listBibl source="nk-aut:670">
                  <bibl />
               </listBibl>
               <note type="additional">
                  <p>12. vladař rožmberského domu, hejtman Bechyňského kraje</p>
               </note>
               <listBibl>
                  <!\-\- next -\-\>
                  <bibl><author>Zíbrt</author><citedRange>sv. 1, s. 516-517</citedRange></bibl>
                  <!\-\- before-Balbin -\-\>
                  <bibl />
                  <!\-\- encyclopaedie -\-\>
                  <bibl><title>OSN</title> <citedRange>sv. 22, s. 34-35</citedRange></bibl>
                  <!\-\- outside-hiu \-\->
                  <bibl />
               </listBibl>
               <note>
                  <ref type="NK-AUT">https://aleph.nkp.cz/F/?func=direct&amp;doc_number=000071753&amp;local_base=AUT</ref>
                  <ref type="Wikipedia">https://cs.wikipedia.org/wiki/Petr_Vok_z_Ro%C5%BEmberka</ref>
                  <ref type="hiu-biblio">https://biblio.hiu.cas.cz/records/34fc8e9f-451a-4376-ad3f-dd28c6d17075</ref>
                  <ref type="hiu-bio" />
                  <ref type="reholnici" />
               </note>
            </person>
  -->
  <xsl:template name="person">
    <xsl:param name="items" as="xs:string*" tunnel="true"/>
    <xsl:variable name="name" select="$items[6]"/>
    <person xml:id="{xbf:create-xml-id($name)}" xmlns="http://www.tei-c.org/ns/1.0">
      <persName><xsl:value-of select="$name"/> </persName>
      <xsl:call-template name="process-references" />
    </person>
  </xsl:template>
  
  <xsl:template name="process-references">
    <xsl:param name="items" as="xs:string*" tunnel="true" />
    <xsl:if test="$items[8] != ''">
      <idno type="Wikidata" corresp="{$items[7]}">
        <xsl:value-of select="$items[8]" />
      </idno>
    </xsl:if>
    <xsl:if test="$items[9] != ''">
      <idno type="VIAF" corresp="{$items[9]}">
        <xsl:value-of select="$items[9]" />
      </idno>
    </xsl:if>
    <xsl:if test="$items[10] != ''">
      <idno type="NK-AUT" corresp="{$items[10]}">
        <xsl:value-of select="$items[10]" />
      </idno>
    </xsl:if>
    <xsl:if test="$items[11] != ''">
      <idno type="CAM" corresp="{$items[11]}">
        <xsl:value-of select="$items[11]" />
      </idno>
    </xsl:if>
    <xsl:choose>
      <xsl:when test="starts-with($items[12], 'http')">
        <ref>
          <xsl:value-of select="$items[12]" />
        </ref>
      </xsl:when>
      <xsl:when test="$items[12] != ''">
        <bibl>
          <xsl:value-of select="$items[12]" />
        </bibl>
      </xsl:when>
    </xsl:choose>
  </xsl:template>
  
  <!--
    <personGrp xml:id="z-Rozmberka">
    <persName>
      <nameLink>z</nameLink>
      <placeName>Rožmberka</placeName>
    </persName>
    <persName source="nk-aut:1003">Rožmberkové</persName>
    <persName source="nk-aut:4003">z Rožmberka</persName>
    <persName>Rosenberg</persName>
    <persName>z Rosenberka</persName>
    <death>1611</death> <!-\- BL -\->
    <note source="nk-aut:6780"><p>Český šlechtický rod.</p> </note>
    <note><p>Panský rod vymřel v roce <date>1611</date> smrtí Petra Voka z Rožmberka.</p></note>
    <idno type="NK-AUT">jx20060323037</idno>
    <idno type="NK-AUT-SYS">000335954</idno>
    <listBibl>
      <bibl><author>Zíbrt</author> <citedRange>sv. 1, s. 514-518</citedRange></bibl>
      <bibl><author>Paprocký</author>, <title>Diadochus</title> <citedRange>sv. 1, s. 514-518</citedRange></bibl>
      <bibl><author>Březan</author>, <title>Rosenberské kroniky krátký a summovni výtah, sepsaný na konci léta 1609 v Třeboni</title></bibl>
      <bibl><author><surname>Heermanus</surname>, <forename>Norbert</forename></author>, <title>Rosenberg'sche Chronik</title></bibl>
      <bibl><author><forename>Gerard</forename><nameLink>de </nameLink><surname>Roo</surname></author>, <title>Annales oder histor. Chronick der Fürsten zu Österreich</title>,<pubPlace>Augsburg</pubPlace><date>1621</date></bibl>
      <bibl><author><forename>B.</forename><surname>Balbin</surname></author>, <title>Balbin B., Tabula exhibens genealogiam inclytae domus principum Ursinorum de R. in Bohemia summo labore et diligentia ex MMSS. Codicibus et memoriis Rosensium concinnata. Miscell. dec. II, lib. II, pars. II.</title><citedRange /></bibl>
      <bibl><title>OSN</title><citedRange>sv. 22, s. 28-35</citedRange></bibl>
      <bibl><author>Hrdinová</author>, <title>Erby</title><citedRange>s. XXX</citedRange></bibl>
    </listBibl>
    <note>
      <ref type="NK-AUT">https://aleph.nkp.cz/F/?func=direct&amp;doc_number=000335954&amp;local_base=AUT</ref>
      <ref type="Wikipedia">https://cs.wikipedia.org/wiki/Ro%C5%BEmberkov%C3%A9</ref>
      <ref type="hiu-biblio">https://biblio.hiu.cas.cz/records/786b90bb-415d-427e-9db9-603d30af3092</ref>
    </note>
  </personGrp>
  -->
  
  <xsl:template name="noble-house">
    <xsl:param name="items" as="xs:string*" tunnel="true" />
    <xsl:variable name="name" select="$items[6]"/>
    <personGrp xml:id="{xbf:create-xml-id($name)}" xmlns="http://www.tei-c.org/ns/1.0">
        <persName><xsl:value-of select="$name"/> </persName>
      <xsl:call-template name="process-references" />
    </personGrp>
  </xsl:template>
  
  <xsl:template name="place">
    <xsl:param name="items" as="xs:string*" tunnel="true"/>
    <xsl:variable name="name" select="$items[6]"/>
    <place xml:id="{xbf:create-xml-id($name)}" xmlns="http://www.tei-c.org/ns/1.0">
      <placeName><xsl:value-of select="$name"/> </placeName>
      <xsl:call-template name="process-references" />
    </place>
  </xsl:template>
  
  <xsl:function name="xbf:create-xml-id">
    <xsl:param name="name" as="xs:string" />
    <xsl:value-of select="xbf:remove-diacritics($name) => translate(' ''', '--') => translate(',ł', '') => replace('-+', '-') "/>
  </xsl:function>
  
  <xsl:function name="xbf:remove-diacritics">
    <xsl:param name="input" />
    <xsl:value-of select="replace(normalize-unicode(normalize-space($input), 'NFD'), '[\p{M}]', '')"/>
  </xsl:function>
  
</xsl:stylesheet>