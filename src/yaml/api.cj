package yaml

import common.*

func yaml_insert_token(parser: yaml_parser_t, pos: Int64, token: yaml_token_t) {
    if (parser.tokens_head > 0 && parser.tokens.size() == parser.tokens.capacity()) {
        if (parser.tokens_head != parser.tokens.size()) {
            copy(parser.tokens, parser.tokens, srcStart: parser.tokens_head)
        }
        let b = parser.tokens[0..(parser.tokens.size() - parser.tokens_head)]
        parser.tokens = ArrayList<yaml_token_t>(parser.tokens.capacity())
        parser.tokens.appendAll(b)
        parser.tokens_head = 0
    }
    parser.tokens.append(token)
    if (pos < 0) {
        return
    }
    copy(
        parser.tokens,
        parser.tokens[(parser.tokens_head + pos)..parser.tokens.size()],
        dstStart: parser.tokens_head + pos + 1
    )
    parser.tokens[parser.tokens_head + pos] = token
}
