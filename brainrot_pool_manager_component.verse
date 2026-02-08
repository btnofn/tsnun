using { /Verse.org/Simulation }
using { /Verse.org/SceneGraph }
using { /Verse.org/Random }

# Central Manager to handle pooling of Lucky Blocks and Brainrots
# カテゴリ別にエンティティをプールし、インスタンス化コストを削減します。

var GlobalPoolManager : weak_map(session, brainrot_pool_manager_component) = map{}

brainrot_pool_manager_component<public> := class<final_super>(component):

    # State: Categorized pools of inactive entities
    var Pool : [string][]entity = map{}

    OnBeginSimulation<override>():void =
        if (set GlobalPoolManager[GetSession()] = Self) {}
        Print("[PoolManager] ✅ Component Active & Registered Global Singleton.")

    # Get an entity from the pool or create a new one
    Acquire<public>(ID : string, ?Mutation : brainrot_mutation = brainrot_mutation.None) : ?entity =

        Suffix := GetMutationSuffix(Mutation)
        PoolKey := "{ID}{Suffix}"
        
        if (PooledList := Pool[PoolKey], PooledList.Length > 0):
            # 1. Take last from pool
            if (Ent := PooledList[PooledList.Length - 1]):
                # Update Pool Map
                var NewList : []entity = array{}
                if (PooledList.Length > 1):
                    for (I := 0..PooledList.Length - 2):
                        if (Item := PooledList[I]):
                            set NewList += array{Item}
                
                if (set Pool[PoolKey] = NewList) {}
                
                # 2. Reset Entity State
                if (Comp := Ent.GetComponent[brainrot_component]):
                    Comp.ResetState()
                    # Ensure mutation is set on recycled entity
                    Comp.SetMutation(Mutation)
                
                Print("[PoolManager] ♻️ Recycled Entity for ID '{PoolKey}'. Pool Size now: {NewList.Length}")
                return option{Ent}
        
        # 3. Fallback: Instantiate new via existing mapping
        Print("[PoolManager] ✨ Instantiating NEW Entity for ID '{PoolKey}' (Pool Empty).")
        return BrainrotToEntity(ID, ?Mutation := Mutation)

    # Return an entity to the pool
    Release<public>(ID : string, Ent : entity):void =
        # 1. Detach from world
        Ent.RemoveFromParent()
        
        # Determine Key from Entity Mutation
        var Suffix : string = ""
        if (Comp := Ent.GetComponent[brainrot_component]):
            set Suffix = GetMutationSuffix(Comp.GetMutation())
            
        PoolKey := "{ID}{Suffix}"
        
        # 2. Add to pool
        var NewList : []entity = array{Ent}
        if (ExistingList := Pool[PoolKey]):
            set NewList = ExistingList + NewList
            
        if (set Pool[PoolKey] = NewList) {}
        Print("[PoolManager] 💾 Returned Entity for ID '{PoolKey}' to pool. Pool Size: {NewList.Length}")

