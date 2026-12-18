(block_mapping_pair
  key:
  (flow_node (plain_scalar (string_scalar) @_key))
  value:
  [
    (block_node (block_scalar) @injection.content)
    (flow_node (plain_scalar (string_scalar) @injection.content))
    (flow_node [(double_quote_scalar) (single_quote_scalar)] @injection.content)]
  (#eq? @_key "query")
  (#set! injection.language "sql"))

(block_mapping_pair
  key:
  (flow_node (plain_scalar (string_scalar) @_key))
  value:
  [
    (block_node (block_scalar) @injection.content)
    (flow_node (plain_scalar (string_scalar) @injection.content))
    (flow_node [(double_quote_scalar) (single_quote_scalar)] @injection.content)]
  (#eq? @_key "hparams_jq")
  (#set! injection.language "jq"))
