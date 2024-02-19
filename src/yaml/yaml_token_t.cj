package yaml

class yaml_token_t {
    // The token type.
    let typ: yaml_token_type_t

    // The start/end of the token.
    let start_mark: yaml_mark_t
    let end_mark: yaml_mark_t

    // The stream encoding (for yaml_STREAM_START_TOKEN).
    var encoding: yaml_encoding_t

    // The alias/anchor/scalar value or tag/tag directive handle
    // (for yaml_ALIAS_TOKEN, yaml_ANCHOR_TOKEN, yaml_SCALAR_TOKEN, yaml_TAG_TOKEN, yaml_TAG_DIRECTIVE_TOKEN).
    let value: Array<UInt8>

    // The tag suffix (for yaml_TAG_TOKEN).
    let suffix: Array<UInt8>

    // The tag directive prefix (for yaml_TAG_DIRECTIVE_TOKEN).
    let prefix: Array<UInt8>

    // The scalar style (for yaml_SCALAR_TOKEN).
    let style: yaml_scalar_style_t

    // The version directive major/minor (for yaml_VERSION_DIRECTIVE_TOKEN).
    let major: Int8
    let minor: Int8

    init(
        typ!: yaml_token_type_t = yaml_NO_TOKEN,
        start_mark!: yaml_mark_t = yaml_mark_t.empty,
        end_mark!: yaml_mark_t = yaml_mark_t.empty,
        encoding!: yaml_encoding_t = yaml_ANY_ENCODING,
        major!: Int8 = 0,
        minor!: Int8 = 0,
        value!: Array<UInt8> = [],
        prefix!: Array<UInt8> = [],
        suffix!: Array<UInt8> = [],
        style!: yaml_scalar_style_t = yaml_ANY_SCALAR_STYLE
    ) {
        this.typ = typ
        this.start_mark = start_mark
        this.end_mark = end_mark
        this.encoding = encoding
        this.major = major
        this.minor = minor
        this.value = value
        this.prefix = prefix
        this.suffix = suffix
        this.style = style
    }
}
