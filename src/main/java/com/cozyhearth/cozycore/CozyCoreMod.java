package com.cozyhearth.cozycore;

import com.mojang.brigadier.Command;
import net.fabricmc.api.ModInitializer;
import net.fabricmc.fabric.api.command.v2.CommandRegistrationCallback;
import net.minecraft.network.chat.Component;
import net.minecraft.commands.Commands;
import net.minecraft.core.Registry;
import net.minecraft.core.registries.BuiltInRegistries;
import net.minecraft.core.registries.Registries;
import net.minecraft.resources.Identifier;
import net.minecraft.resources.ResourceKey;
import net.minecraft.world.item.Item;

public final class CozyCoreMod implements ModInitializer {
    public static final String MOD_ID = "cozycore";
    public static final Item PACK_ICON = register("pack_icon");

    @Override
    public void onInitialize() {
        registerCozyCommand();
    }

    private static Item register(String name) {
        ResourceKey<Item> key =
                ResourceKey.create(Registries.ITEM, Identifier.fromNamespaceAndPath(MOD_ID, name));
        return Registry.register(BuiltInRegistries.ITEM, key, new Item(new Item.Properties().setId(key)));
    }

    private static void registerCozyCommand() {
        CommandRegistrationCallback.EVENT.register((dispatcher, registryAccess, environment) ->
                dispatcher.register(Commands.literal("cozy").executes(context -> {
                    context.getSource().sendSuccess(() -> Component.literal(
                            "Cozy Hearth 1.0.0 - a Vanilla+ pack. Enjoy Farmer's Delight Refabricated, "
                                    + "MCA Reborn villages, cozy building blocks and smooth performance."), false);
                    return Command.SINGLE_SUCCESS;
                })));
    }
}
