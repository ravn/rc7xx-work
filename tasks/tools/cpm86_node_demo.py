"""Fixture-specific LLDB display for typed_test's 16:16 Node pointer.

This is not a general near/far pointer formatter.
"""


class FarNodePointer:
    def __init__(self, value, internal_dict):
        self.value = value

    def update(self):
        return False

    def has_children(self):
        return self.value.GetValueAsUnsigned() != 0

    def num_children(self):
        return int(self.has_children())

    def get_child_index(self, name):
        return 0 if name == "target" else -1

    def get_child_at_index(self, index):
        if index != 0 or not self.has_children():
            return None
        raw = self.value.GetValueAsUnsigned()
        # 0372:0380 -> guest 03aa0 -> converted-core 103aa0.
        address = 0x100000 + ((((raw >> 16) << 4) + (raw & 0xFFFF)) & 0xFFFFF)
        return self.value.CreateValueFromAddress(
            "target", address, self.value.GetType().GetPointeeType()
        )


def __lldb_init_module(debugger, internal_dict):
    debugger.HandleCommand(
        'type synthetic add -w cpm86_node_demo '
        '-l cpm86_node_demo.FarNodePointer "Node *"'
    )
    debugger.HandleCommand("type category enable cpm86_node_demo")
